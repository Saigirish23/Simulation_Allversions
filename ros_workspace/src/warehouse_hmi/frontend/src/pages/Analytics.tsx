import { useQuery } from '@tanstack/react-query';
import { fetchSalesData, fetchTopItems } from '@/lib/api';
import { DashboardLayout } from '@/components/layout/DashboardLayout';
import { SalesChart } from '@/components/dashboard/SalesChart';
import { TopItems } from '@/components/dashboard/TopItems';
import { AreaChart, Area, XAxis, YAxis, CartesianGrid, Tooltip, ResponsiveContainer, LineChart, Line } from 'recharts';
import { TrendingUp, TrendingDown, DollarSign, ShoppingCart, Package, BarChart3 } from 'lucide-react';

const Analytics = () => {
  const { data: weeklyData = [] } = useQuery({ queryKey: ['salesData', 7], queryFn: () => fetchSalesData(7) });
  const { data: monthlyData = [] } = useQuery({ queryKey: ['salesData', 30], queryFn: () => fetchSalesData(30) });
  const { data: topSellingItems = [] } = useQuery({ queryKey: ['topItems', 'selling'], queryFn: () => fetchTopItems('selling') });
  const { data: topStockedItems = [] } = useQuery({ queryKey: ['topItems', 'stocked'], queryFn: () => fetchTopItems('stocked') });
  
  const totalRevenue = monthlyData.reduce((acc: number, d: any) => acc + d.sales, 0);
  const totalOrders = monthlyData.reduce((acc: number, d: any) => acc + d.orders, 0);
  const avgOrderValue = totalOrders > 0 ? totalRevenue / totalOrders : 0;

  return (
    <DashboardLayout title="Analytics" subtitle="Comprehensive sales and inventory analytics">
      <div className="space-y-6">
        {/* Key Metrics */}
        <div className="grid grid-cols-1 md:grid-cols-4 gap-4">
          <div className="bg-card border border-border rounded-xl p-5">
            <div className="flex items-center justify-between mb-3">
              <DollarSign className="w-5 h-5 text-primary" />
              <span className="text-xs text-success flex items-center gap-1">
                <TrendingUp className="w-3 h-3" />
                12%
              </span>
            </div>
            <p className="text-2xl font-bold font-mono text-foreground">${(totalRevenue / 1000).toFixed(0)}K</p>
            <p className="text-sm text-muted-foreground">Monthly Revenue</p>
          </div>
          
          <div className="bg-card border border-border rounded-xl p-5">
            <div className="flex items-center justify-between mb-3">
              <ShoppingCart className="w-5 h-5 text-accent" />
              <span className="text-xs text-success flex items-center gap-1">
                <TrendingUp className="w-3 h-3" />
                8%
              </span>
            </div>
            <p className="text-2xl font-bold font-mono text-foreground">{totalOrders.toLocaleString()}</p>
            <p className="text-sm text-muted-foreground">Total Orders</p>
          </div>
          
          <div className="bg-card border border-border rounded-xl p-5">
            <div className="flex items-center justify-between mb-3">
              <BarChart3 className="w-5 h-5 text-warning" />
              <span className="text-xs text-destructive flex items-center gap-1">
                <TrendingDown className="w-3 h-3" />
                3%
              </span>
            </div>
            <p className="text-2xl font-bold font-mono text-foreground">${avgOrderValue.toFixed(0)}</p>
            <p className="text-sm text-muted-foreground">Avg Order Value</p>
          </div>
          
          <div className="bg-card border border-border rounded-xl p-5">
            <div className="flex items-center justify-between mb-3">
              <Package className="w-5 h-5 text-success" />
              <span className="text-xs text-success flex items-center gap-1">
                <TrendingUp className="w-3 h-3" />
                15%
              </span>
            </div>
            <p className="text-2xl font-bold font-mono text-foreground">98.5%</p>
            <p className="text-sm text-muted-foreground">Fulfillment Rate</p>
          </div>
        </div>

        {/* Main Sales Chart */}
        <SalesChart />

        {/* Additional Charts */}
        <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
          {/* Orders Trend */}
          <div className="bg-card border border-border rounded-xl p-6">
            <h3 className="font-semibold text-foreground mb-4">Orders Trend (7 Days)</h3>
            <div className="h-[250px]">
              <ResponsiveContainer width="100%" height="100%">
                <LineChart data={weeklyData}>
                  <CartesianGrid strokeDasharray="3 3" stroke="hsl(222, 47%, 16%)" />
                  <XAxis 
                    dataKey="date" 
                    stroke="hsl(215, 20%, 55%)"
                    tick={{ fill: 'hsl(215, 20%, 55%)', fontSize: 11 }}
                    tickFormatter={(value) => new Date(value).toLocaleDateString('en-US', { weekday: 'short' })}
                  />
                  <YAxis 
                    stroke="hsl(215, 20%, 55%)"
                    tick={{ fill: 'hsl(215, 20%, 55%)', fontSize: 11 }}
                  />
                  <Tooltip
                    contentStyle={{
                      backgroundColor: 'hsl(222, 47%, 9%)',
                      border: '1px solid hsl(222, 47%, 16%)',
                      borderRadius: '8px',
                    }}
                  />
                  <Line 
                    type="monotone" 
                    dataKey="orders" 
                    stroke="hsl(187, 85%, 43%)" 
                    strokeWidth={2}
                    dot={{ fill: 'hsl(187, 85%, 43%)', strokeWidth: 2 }}
                  />
                </LineChart>
              </ResponsiveContainer>
            </div>
          </div>

          {/* Revenue Distribution */}
          <div className="bg-card border border-border rounded-xl p-6">
            <h3 className="font-semibold text-foreground mb-4">Revenue Trend (7 Days)</h3>
            <div className="h-[250px]">
              <ResponsiveContainer width="100%" height="100%">
                <AreaChart data={weeklyData}>
                  <defs>
                    <linearGradient id="revenueGrad" x1="0" y1="0" x2="0" y2="1">
                      <stop offset="5%" stopColor="hsl(142, 76%, 36%)" stopOpacity={0.4} />
                      <stop offset="95%" stopColor="hsl(142, 76%, 36%)" stopOpacity={0} />
                    </linearGradient>
                  </defs>
                  <CartesianGrid strokeDasharray="3 3" stroke="hsl(222, 47%, 16%)" />
                  <XAxis 
                    dataKey="date" 
                    stroke="hsl(215, 20%, 55%)"
                    tick={{ fill: 'hsl(215, 20%, 55%)', fontSize: 11 }}
                    tickFormatter={(value) => new Date(value).toLocaleDateString('en-US', { weekday: 'short' })}
                  />
                  <YAxis 
                    stroke="hsl(215, 20%, 55%)"
                    tick={{ fill: 'hsl(215, 20%, 55%)', fontSize: 11 }}
                    tickFormatter={(value) => `$${(value / 1000).toFixed(0)}k`}
                  />
                  <Tooltip
                    contentStyle={{
                      backgroundColor: 'hsl(222, 47%, 9%)',
                      border: '1px solid hsl(222, 47%, 16%)',
                      borderRadius: '8px',
                    }}
                    formatter={(value: number) => [`$${value.toLocaleString()}`, 'Revenue']}
                  />
                  <Area 
                    type="monotone" 
                    dataKey="sales" 
                    stroke="hsl(142, 76%, 36%)" 
                    strokeWidth={2}
                    fill="url(#revenueGrad)"
                  />
                </AreaChart>
              </ResponsiveContainer>
            </div>
          </div>
        </div>

        {/* Top Items */}
        <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
          <TopItems title="Top Selling Items" items={topSellingItems} variant="selling" />
          <TopItems title="Top Stocked Items" items={topStockedItems} variant="stocked" />
        </div>
      </div>
    </DashboardLayout>
  );
};

export default Analytics;
