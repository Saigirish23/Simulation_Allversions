import { Bell, Search, Wifi, Battery } from 'lucide-react';
import { useQuery } from '@tanstack/react-query';
import { fetchRobotStatus } from '@/lib/api';
import { Button } from '@/components/ui/button';
import { cn } from '@/lib/utils';

interface HeaderProps {
  title: string;
  subtitle?: string;
}

export const Header = ({ title, subtitle }: HeaderProps) => {
  const { data: robotStatus = { battery: 0, isOnline: false, wifiConnected: false } } = useQuery({
    queryKey: ['robotStatus'],
    queryFn: fetchRobotStatus
  });

  const batteryColor = robotStatus.battery > 50 ? 'text-success' : robotStatus.battery > 20 ? 'text-warning' : 'text-destructive';

  return (
    <header className="h-16 border-b border-border bg-card/50 backdrop-blur-xl sticky top-0 z-40">
      <div className="h-full px-6 flex items-center justify-between">
        <div>
          <h1 className="text-xl font-semibold text-foreground">{title}</h1>
          {subtitle && <p className="text-sm text-muted-foreground">{subtitle}</p>}
        </div>

        <div className="flex items-center gap-4">
          {/* Robot Status Indicators */}
          <div className="flex items-center gap-3 px-4 py-2 rounded-lg bg-secondary/50 border border-border">
            <div className="flex items-center gap-1.5">
              <div className={cn(
                'w-2 h-2 rounded-full',
                robotStatus.isOnline ? 'bg-success animate-pulse' : 'bg-destructive'
              )} />
              <span className="text-xs font-mono text-muted-foreground">ROBOT</span>
            </div>
            <div className="w-px h-4 bg-border" />
            <div className="flex items-center gap-1">
              <Wifi className={cn('w-4 h-4', robotStatus.wifiConnected ? 'text-success' : 'text-muted-foreground')} />
            </div>
            <div className="w-px h-4 bg-border" />
            <div className="flex items-center gap-1">
              <Battery className={cn('w-4 h-4', batteryColor)} />
              <span className={cn('text-xs font-mono', batteryColor)}>{robotStatus.battery}%</span>
            </div>
          </div>

          {/* Search */}
          <div className="relative">
            <Search className="absolute left-3 top-1/2 -translate-y-1/2 w-4 h-4 text-muted-foreground" />
            <input
              type="text"
              placeholder="Search..."
              className="w-64 h-9 pl-9 pr-4 rounded-lg bg-secondary border border-border text-sm text-foreground placeholder:text-muted-foreground focus:outline-none focus:ring-2 focus:ring-primary/50"
            />
          </div>

          {/* Notifications */}
          <Button variant="ghost" size="icon" className="relative">
            <Bell className="w-5 h-5" />
            <span className="absolute top-1 right-1 w-2 h-2 rounded-full bg-primary" />
          </Button>
        </div>
      </div>
    </header>
  );
};
