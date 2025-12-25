import { ReactNode } from 'react';
import { cn } from '@/lib/utils';
import { TrendingUp, TrendingDown } from 'lucide-react';

interface StatsCardProps {
  title: string;
  value: string | number;
  icon: ReactNode;
  trend?: number;
  trendLabel?: string;
  variant?: 'default' | 'primary' | 'accent';
}

export const StatsCard = ({ title, value, icon, trend, trendLabel, variant = 'default' }: StatsCardProps) => {
  const isPositive = trend && trend > 0;

  return (
    <div className={cn(
      'p-5 rounded-xl border transition-all duration-200 hover:shadow-lg',
      variant === 'primary' && 'bg-primary/5 border-primary/20',
      variant === 'accent' && 'bg-accent/5 border-accent/20',
      variant === 'default' && 'bg-card border-border'
    )}>
      <div className="flex items-start justify-between mb-4">
        <div className={cn(
          'p-2.5 rounded-lg',
          variant === 'primary' && 'bg-primary/10',
          variant === 'accent' && 'bg-accent/10',
          variant === 'default' && 'bg-secondary'
        )}>
          {icon}
        </div>
        {trend !== undefined && (
          <div className={cn(
            'flex items-center gap-1 text-sm font-medium',
            isPositive ? 'text-success' : 'text-destructive'
          )}>
            {isPositive ? <TrendingUp className="w-4 h-4" /> : <TrendingDown className="w-4 h-4" />}
            <span>{Math.abs(trend)}%</span>
          </div>
        )}
      </div>
      <div>
        <h3 className="text-2xl font-bold text-foreground font-mono">{value}</h3>
        <p className="text-sm text-muted-foreground mt-1">{title}</p>
        {trendLabel && (
          <p className="text-xs text-muted-foreground mt-2">{trendLabel}</p>
        )}
      </div>
    </div>
  );
};
