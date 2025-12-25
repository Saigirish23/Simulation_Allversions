import { useQuery } from '@tanstack/react-query';
import { fetchRacks, fetchTopItems, fetchRobotStatus } from '@/lib/api';
import { DashboardLayout } from '@/components/layout/DashboardLayout';
import { StatsCard } from '@/components/dashboard/StatsCard';
import { SalesChart } from '@/components/dashboard/SalesChart';
import { TopItems } from '@/components/dashboard/TopItems';
import { OrdersWidget } from '@/components/dashboard/OrdersWidget';
import { ShareDataModal } from '@/components/dashboard/ShareDataModal';
import { Package, QrCode, Layers, Bot, AlertTriangle } from 'lucide-react';
import { Rack } from '@/types/warehouse';

const Index = () => {
  const { data: racks = [] } = useQuery({ queryKey: ['racks'], queryFn: fetchRacks });
  const { data: topSellingItems = [] } = useQuery({ queryKey: ['topItems', 'selling'], queryFn: () => fetchTopItems('selling') });
  const { data: topStockedItems = [] } = useQuery({ queryKey: ['topItems', 'stocked'], queryFn: () => fetchTopItems('stocked') });
  const { data: robotStatus = { isOnline: false, maintenanceItems: [] } } = useQuery({ queryKey: ['robotStatus'], queryFn: fetchRobotStatus });

  const totalParcels = racks.reduce((acc: number, rack: Rack) => 
    acc + rack.shelves.reduce((shelfAcc, shelf) => shelfAcc + shelf.parcels.length, 0), 0
  );

  const totalScanned = racks.reduce((acc: number, rack: Rack) => 
    acc + rack.shelves.reduce((shelfAcc, shelf) => shelfAcc + shelf.parcels.length, 0), 0
  );

  const duplicateScans = racks.reduce((acc: number, rack: Rack) => 
    acc + rack.shelves.reduce((shelfAcc, shelf) => 
      shelfAcc + shelf.parcels.filter(p => p.isScannedMultipleTimes).length, 0), 0
  );

  const maintenanceAlerts = robotStatus.maintenanceItems.filter(
    (item: any) => item.status === 'warning' || item.status === 'critical'
  ).length;

  return (
    <DashboardLayout title="Dashboard" subtitle="Warehouse Stock Management Overview">
      {/* Quick Stats */}
      <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-5 gap-4 mb-6">
        <StatsCard
          title="Total Racks"
          value={racks.length}
          icon={<Layers className="w-5 h-5 text-primary" />}
          variant="primary"
        />
        <StatsCard
          title="Total Parcels"
          value={totalParcels}
          icon={<Package className="w-5 h-5 text-accent" />}
          trend={12}
          trendLabel="vs last week"
          variant="accent"
        />
        <StatsCard
          title="QR Codes Scanned"
          value={totalScanned}
          icon={<QrCode className="w-5 h-5 text-foreground" />}
          trend={8}
          trendLabel="today"
        />
        <StatsCard
          title="Robot Status"
          value={robotStatus.isOnline ? 'Online' : 'Offline'}
          icon={<Bot className="w-5 h-5 text-success" />}
        />
        <StatsCard
          title="Maintenance Alerts"
          value={maintenanceAlerts}
          icon={<AlertTriangle className="w-5 h-5 text-warning" />}
        />
      </div>

      {/* Main Content */}
      <div className="space-y-6">
        {/* Sales Chart with Share Button */}
        <div className="flex items-start gap-4">
          <div className="flex-1">
            <SalesChart />
          </div>
          <ShareDataModal />
        </div>

        {/* Top Items */}
        <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
          <TopItems title="Top Selling Items" items={topSellingItems} variant="selling" />
          <TopItems title="Top Stocked Items" items={topStockedItems} variant="stocked" />
        </div>

        {/* Orders */}
        <OrdersWidget />

        {/* Duplicate Scan Notification */}
        {duplicateScans > 0 && (
          <div className="bg-success/5 border border-success/20 rounded-xl p-4 flex items-center gap-4">
            <div className="p-3 rounded-lg bg-success/10">
              <QrCode className="w-6 h-6 text-success" />
            </div>
            <div>
              <h4 className="font-medium text-foreground">Duplicate Scans Detected</h4>
              <p className="text-sm text-muted-foreground">
                {duplicateScans} parcel(s) have been scanned multiple times. These are marked with a green indicator in the warehouse map.
              </p>
            </div>
          </div>
        )}
      </div>
    </DashboardLayout>
  );
};

export default Index;
