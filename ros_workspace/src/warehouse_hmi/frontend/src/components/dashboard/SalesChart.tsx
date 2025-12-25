import { useState } from 'react';
import { AreaChart, Area, XAxis, YAxis, CartesianGrid, Tooltip, ResponsiveContainer } from 'recharts';
import { useQuery } from '@tanstack/react-query';
import { fetchSalesData } from '@/lib/api';
import { Button } from '@/components/ui/button';
import { cn } from '@/lib/utils';

type TimeRange = 'today' | 'yesterday' | 'week' | 'lastWeek' | 'month' | 'lastMonth' | 'year';

const timeRanges: { key: TimeRange; label: string }[] = [
  { key: 'today', label: 'Today' },
  { key: 'yesterday', label: 'Yesterday' },
  { key: 'week', label: 'This Week' },
  { key: 'lastWeek', label: 'Last Week' },
  { key: 'month', label: 'This Month' },
  { key: 'lastMonth', label: 'Last Month' },
  { key: 'year', label: 'This Year' },
];

const getDaysForRange = (range: TimeRange): number => {
  switch (range) {
    case 'today': return 1;
    case 'yesterday': return 1;
    case 'week': return 7;
    case 'lastWeek': return 7;
    case 'month': return 30;
    case 'lastMonth': return 30;
    case 'year': return 365;
    default: return 7;
  }
};

export const SalesChart = () => {
  const [selectedRange, setSelectedRange] = useState<TimeRange>('week');

  const { data = [] } = useQuery({
    queryKey: ['salesData', selectedRange],
    queryFn: () => fetchSalesData(getDaysForRange(selectedRange))
  });

  const totalSales = data.reduce((acc: number, item: any) => acc + item.sales, 0);
  const totalOrders = data.reduce((acc: number, item: any) => acc + item.orders, 0);

  return (
    <div className="bg-card border border-border rounded-xl p-6">
      <div className="flex items-center justify-between mb-6">
        <div>
          <h3 className="text-lg font-semibold text-foreground">Sales Overview</h3>
          <div className="flex items-center gap-6 mt-2">
            <div>
              <span className="text-2xl font-bold text-foreground font-mono">
                ${totalSales.toLocaleString()}
              </span>
              <span className="text-sm text-muted-foreground ml-2">Total Sales</span>
            </div>
            <div className="w-px h-8 bg-border" />
            <div>
              <span className="text-2xl font-bold text-accent font-mono">
                {totalOrders.toLocaleString()}
              </span>
              <span className="text-sm text-muted-foreground ml-2">Orders</span>
            </div>
          </div>
        </div>
        <div className="flex gap-1 flex-wrap justify-end">
          {timeRanges.map((range) => (
            <Button
              key={range.key}
              variant={selectedRange === range.key ? 'default' : 'ghost'}
              size="sm"
              onClick={() => setSelectedRange(range.key)}
              className={cn(
                'text-xs',
                selectedRange === range.key && 'bg-primary text-primary-foreground'
              )}
            >
              {range.label}
            </Button>
          ))}
        </div>
      </div>

      <div className="h-[300px]">
        <ResponsiveContainer width="100%" height="100%">
          <AreaChart data={data} margin={{ top: 10, right: 10, left: 0, bottom: 0 }}>
            <defs>
              <linearGradient id="salesGradient" x1="0" y1="0" x2="0" y2="1">
                <stop offset="5%" stopColor="hsl(38, 92%, 50%)" stopOpacity={0.3} />
                <stop offset="95%" stopColor="hsl(38, 92%, 50%)" stopOpacity={0} />
              </linearGradient>
              <linearGradient id="ordersGradient" x1="0" y1="0" x2="0" y2="1">
                <stop offset="5%" stopColor="hsl(187, 85%, 43%)" stopOpacity={0.3} />
                <stop offset="95%" stopColor="hsl(187, 85%, 43%)" stopOpacity={0} />
              </linearGradient>
            </defs>
            <CartesianGrid strokeDasharray="3 3" stroke="hsl(222, 47%, 16%)" />
            <XAxis 
              dataKey="date" 
              stroke="hsl(215, 20%, 55%)"
              tick={{ fill: 'hsl(215, 20%, 55%)', fontSize: 12 }}
              tickFormatter={(value) => new Date(value).toLocaleDateString('en-US', { month: 'short', day: 'numeric' })}
            />
            <YAxis 
              yAxisId="sales"
              stroke="hsl(215, 20%, 55%)"
              tick={{ fill: 'hsl(215, 20%, 55%)', fontSize: 12 }}
              tickFormatter={(value) => `$${(value / 1000).toFixed(0)}k`}
            />
            <YAxis 
              yAxisId="orders"
              orientation="right"
              stroke="hsl(215, 20%, 55%)"
              tick={{ fill: 'hsl(215, 20%, 55%)', fontSize: 12 }}
            />
            <Tooltip
              contentStyle={{
                backgroundColor: 'hsl(222, 47%, 9%)',
                border: '1px solid hsl(222, 47%, 16%)',
                borderRadius: '8px',
                color: 'hsl(210, 40%, 98%)',
              }}
              formatter={(value: number, name: string) => [
                name === 'sales' ? `$${value.toLocaleString()}` : value,
                name === 'sales' ? 'Sales' : 'Orders'
              ]}
            />
            <Area
              yAxisId="sales"
              type="monotone"
              dataKey="sales"
              stroke="hsl(38, 92%, 50%)"
              strokeWidth={2}
              fill="url(#salesGradient)"
            />
            <Area
              yAxisId="orders"
              type="monotone"
              dataKey="orders"
              stroke="hsl(187, 85%, 43%)"
              strokeWidth={2}
              fill="url(#ordersGradient)"
            />
          </AreaChart>
        </ResponsiveContainer>
      </div>
    </div>
  );
};
