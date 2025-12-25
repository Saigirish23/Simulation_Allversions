import { AreaChart, Area, XAxis, YAxis, ResponsiveContainer, Tooltip } from 'recharts';
import { useQuery } from '@tanstack/react-query';
import { fetchIncomingOrders } from '@/lib/api';
import { Package, Truck, ArrowDown, ArrowUp } from 'lucide-react';
import { cn } from '@/lib/utils';

const generateOutgoingData = () => {
  return [
    { period: 'Today', orders: 35, items: 156 },
    { period: 'Tomorrow', orders: 42, items: 234 },
    { period: 'Wed', orders: 28, items: 112 },
    { period: 'Thu', orders: 55, items: 287 },
    { period: 'Fri', orders: 38, items: 198 },
    { period: 'Sat', orders: 22, items: 89 },
    { period: 'Sun', orders: 15, items: 67 },
  ];
};

export const OrdersWidget = () => {
  const { data: incomingOrders = [] } = useQuery({
    queryKey: ['incomingOrders'],
    queryFn: fetchIncomingOrders
  });

  const outgoingData = generateOutgoingData();
  
  return (
    <div className="grid grid-cols-1 lg:grid-cols-2 gap-4">
      {/* Incoming Orders */}
      <div className="bg-card border border-border rounded-xl p-6">
        <div className="flex items-center gap-3 mb-4">
          <div className="p-2 rounded-lg bg-success/10">
            <ArrowDown className="w-5 h-5 text-success" />
          </div>
          <div>
            <h3 className="font-semibold text-foreground">Incoming Orders</h3>
            <p className="text-sm text-muted-foreground">Expected arrivals</p>
          </div>
        </div>
        
        <div className="space-y-3">
          {incomingOrders.map((order: any) => (
            <div key={order.id} className="flex items-center justify-between p-3 rounded-lg bg-secondary/30">
              <div className="flex items-center gap-3">
                <Truck className="w-4 h-4 text-muted-foreground" />
                <div>
                  <p className="text-sm font-medium text-foreground">{order.source}</p>
                  <p className="text-xs text-muted-foreground">
                    {new Date(order.expectedAt).toLocaleString('en-US', {
                      month: 'short',
                      day: 'numeric',
                      hour: '2-digit',
                      minute: '2-digit',
                    })}
                  </p>
                </div>
              </div>
              <div className="text-right">
                <p className="font-mono text-sm font-semibold text-foreground">{order.items} items</p>
                <span className={cn(
                  'text-xs px-2 py-0.5 rounded-full',
                  order.status === 'arriving' && 'bg-success/10 text-success',
                  order.status === 'in-transit' && 'bg-warning/10 text-warning',
                  order.status === 'pending' && 'bg-muted text-muted-foreground'
                )}>
                  {order.status}
                </span>
              </div>
            </div>
          ))}
        </div>
      </div>

      {/* Outgoing Orders */}
      <div className="bg-card border border-border rounded-xl p-6">
        <div className="flex items-center gap-3 mb-4">
          <div className="p-2 rounded-lg bg-primary/10">
            <ArrowUp className="w-5 h-5 text-primary" />
          </div>
          <div>
            <h3 className="font-semibold text-foreground">Outgoing Schedule</h3>
            <p className="text-sm text-muted-foreground">This week's dispatch</p>
          </div>
        </div>
        
        <div className="h-[180px]">
          <ResponsiveContainer width="100%" height="100%">
            <AreaChart data={outgoingData} margin={{ top: 10, right: 10, left: -20, bottom: 0 }}>
              <defs>
                <linearGradient id="outgoingGradient" x1="0" y1="0" x2="0" y2="1">
                  <stop offset="5%" stopColor="hsl(38, 92%, 50%)" stopOpacity={0.4} />
                  <stop offset="95%" stopColor="hsl(38, 92%, 50%)" stopOpacity={0} />
                </linearGradient>
              </defs>
              <XAxis 
                dataKey="period" 
                stroke="hsl(215, 20%, 55%)"
                tick={{ fill: 'hsl(215, 20%, 55%)', fontSize: 11 }}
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
                  color: 'hsl(210, 40%, 98%)',
                }}
              />
              <Area
                type="monotone"
                dataKey="orders"
                stroke="hsl(38, 92%, 50%)"
                strokeWidth={2}
                fill="url(#outgoingGradient)"
              />
            </AreaChart>
          </ResponsiveContainer>
        </div>
      </div>
    </div>
  );
};
