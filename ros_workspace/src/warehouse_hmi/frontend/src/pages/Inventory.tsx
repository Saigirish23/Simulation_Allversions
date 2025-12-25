import { DashboardLayout } from '@/components/layout/DashboardLayout';
import { useQuery } from '@tanstack/react-query';
import { fetchRacks } from '@/lib/api';
import { Rack } from '@/types/warehouse';
import { Package, QrCode, Layers, Search, Filter } from 'lucide-react';
import { useState } from 'react';
import { cn } from '@/lib/utils';
import { Button } from '@/components/ui/button';

const Inventory = () => {
  const { data: racks = [] } = useQuery({ queryKey: ['racks'], queryFn: fetchRacks });
  const [searchQuery, setSearchQuery] = useState('');
  const [selectedRack, setSelectedRack] = useState<string | null>(null);

  // Flatten all parcels with rack info
  const allParcels = racks.flatMap((rack: Rack) =>
    rack.shelves.flatMap(shelf =>
      shelf.parcels.map(parcel => ({
        ...parcel,
        rackName: rack.name,
        rackId: rack.id,
        shelfLevel: shelf.level,
      }))
    )
  );

  const filteredParcels = allParcels.filter(parcel => {
    const matchesSearch = 
      parcel.data.productName.toLowerCase().includes(searchQuery.toLowerCase()) ||
      parcel.qrCode.toLowerCase().includes(searchQuery.toLowerCase()) ||
      parcel.data.sku.toLowerCase().includes(searchQuery.toLowerCase());
    
    const matchesRack = !selectedRack || parcel.rackId === selectedRack;
    
    return matchesSearch && matchesRack;
  });

  const totalScanned = allParcels.length;
  const duplicates = allParcels.filter(p => p.isScannedMultipleTimes).length;

  return (
    <DashboardLayout title="Inventory" subtitle="View and manage all scanned parcels">
      {/* Stats */}
      <div className="grid grid-cols-1 md:grid-cols-4 gap-4 mb-6">
        <div className="bg-card border border-border rounded-xl p-5">
          <div className="flex items-center gap-3 mb-2">
            <QrCode className="w-5 h-5 text-primary" />
            <span className="text-sm text-muted-foreground">Total QR Scanned</span>
          </div>
          <p className="text-2xl font-bold font-mono text-foreground">{totalScanned}</p>
        </div>
        <div className="bg-card border border-border rounded-xl p-5">
          <div className="flex items-center gap-3 mb-2">
            <Layers className="w-5 h-5 text-accent" />
            <span className="text-sm text-muted-foreground">Total Racks</span>
          </div>
          <p className="text-2xl font-bold font-mono text-foreground">{racks.length}</p>
        </div>
        <div className="bg-card border border-border rounded-xl p-5">
          <div className="flex items-center gap-3 mb-2">
            <Package className="w-5 h-5 text-warning" />
            <span className="text-sm text-muted-foreground">Avg per Rack</span>
          </div>
          <p className="text-2xl font-bold font-mono text-foreground">
            {racks.length > 0 ? (totalScanned / racks.length).toFixed(1) : '0.0'}
          </p>
        </div>
        <div className="bg-card border border-border rounded-xl p-5">
          <div className="flex items-center gap-3 mb-2">
            <div className="w-5 h-5 rounded-full bg-success flex items-center justify-center">
              <span className="text-xs text-success-foreground">✓</span>
            </div>
            <span className="text-sm text-muted-foreground">Duplicate Scans</span>
          </div>
          <p className="text-2xl font-bold font-mono text-success">{duplicates}</p>
        </div>
      </div>

      {/* Filters */}
      <div className="flex flex-wrap gap-4 mb-6">
        <div className="relative flex-1 min-w-[250px]">
          <Search className="absolute left-3 top-1/2 -translate-y-1/2 w-4 h-4 text-muted-foreground" />
          <input
            type="text"
            value={searchQuery}
            onChange={(e) => setSearchQuery(e.target.value)}
            placeholder="Search by product, QR code, or SKU..."
            className="w-full h-10 pl-10 pr-4 rounded-lg bg-card border border-border text-foreground text-sm placeholder:text-muted-foreground focus:outline-none focus:ring-2 focus:ring-primary/50"
          />
        </div>
        <div className="flex gap-2 flex-wrap">
          <Button
            variant={selectedRack === null ? 'default' : 'outline'}
            size="sm"
            onClick={() => setSelectedRack(null)}
          >
            All Racks
          </Button>
          {racks.map((rack: Rack) => (
            <Button
              key={rack.id}
              variant={selectedRack === rack.id ? 'default' : 'outline'}
              size="sm"
              onClick={() => setSelectedRack(rack.id)}
            >
              {rack.name}
            </Button>
          ))}
        </div>
      </div>

      {/* Inventory Table */}
      <div className="bg-card border border-border rounded-xl overflow-hidden">
        <div className="overflow-x-auto">
          <table className="w-full">
            <thead>
              <tr className="border-b border-border bg-secondary/30">
                <th className="text-left p-4 text-sm font-medium text-muted-foreground">QR Code</th>
                <th className="text-left p-4 text-sm font-medium text-muted-foreground">Product</th>
                <th className="text-left p-4 text-sm font-medium text-muted-foreground">SKU</th>
                <th className="text-left p-4 text-sm font-medium text-muted-foreground">Rack</th>
                <th className="text-left p-4 text-sm font-medium text-muted-foreground">Shelf</th>
                <th className="text-left p-4 text-sm font-medium text-muted-foreground">Destination</th>
                <th className="text-left p-4 text-sm font-medium text-muted-foreground">Priority</th>
                <th className="text-left p-4 text-sm font-medium text-muted-foreground">Status</th>
              </tr>
            </thead>
            <tbody>
              {filteredParcels.map((parcel) => (
                <tr key={parcel.id} className="border-b border-border hover:bg-secondary/20 transition-colors">
                  <td className="p-4">
                    <span className="font-mono text-sm text-foreground">{parcel.qrCode}</span>
                  </td>
                  <td className="p-4">
                    <span className="text-foreground">{parcel.data.productName}</span>
                  </td>
                  <td className="p-4">
                    <span className="font-mono text-sm text-muted-foreground">{parcel.data.sku}</span>
                  </td>
                  <td className="p-4">
                    <span className="px-2 py-1 rounded bg-primary/10 text-primary text-xs font-medium">
                      {parcel.rackName}
                    </span>
                  </td>
                  <td className="p-4">
                    <span className="text-muted-foreground">Level {parcel.shelfLevel}</span>
                  </td>
                  <td className="p-4">
                    <span className="text-foreground">{parcel.data.destination}</span>
                  </td>
                  <td className="p-4">
                    <span className={cn(
                      'px-2 py-1 rounded text-xs font-medium',
                      parcel.data.priority === 'High' && 'bg-destructive/10 text-destructive',
                      parcel.data.priority === 'Medium' && 'bg-warning/10 text-warning',
                      parcel.data.priority === 'Low' && 'bg-muted text-muted-foreground'
                    )}>
                      {parcel.data.priority}
                    </span>
                  </td>
                  <td className="p-4">
                    {parcel.isScannedMultipleTimes ? (
                      <span className="flex items-center gap-1 text-success text-sm">
                        <span className="w-2 h-2 rounded-full bg-success" />
                        Verified
                      </span>
                    ) : (
                      <span className="text-muted-foreground text-sm">Scanned</span>
                    )}
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
        
        {filteredParcels.length === 0 && (
          <div className="text-center py-12">
            <Package className="w-12 h-12 mx-auto text-muted-foreground mb-4" />
            <p className="text-muted-foreground">No parcels found matching your criteria.</p>
          </div>
        )}
      </div>
    </DashboardLayout>
  );
};

export default Inventory;
