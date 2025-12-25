import { TopItem } from '@/types/warehouse';
import { cn } from '@/lib/utils';
import { Package, TrendingUp } from 'lucide-react';

interface TopItemsProps {
  title: string;
  items: TopItem[];
  variant: 'selling' | 'stocked';
}

export const TopItems = ({ title, items, variant }: TopItemsProps) => {
  return (
    <div className="bg-card border border-border rounded-xl p-6">
      <div className="flex items-center justify-between mb-4">
        <h3 className="text-lg font-semibold text-foreground">{title}</h3>
        <div className={cn(
          'px-2 py-1 rounded-md text-xs font-medium',
          variant === 'selling' ? 'bg-primary/10 text-primary' : 'bg-accent/10 text-accent'
        )}>
          {variant === 'selling' ? 'Sales' : 'Stock'}
        </div>
      </div>
      
      <div className="space-y-3">
        {items.map((item, index) => (
          <div
            key={item.id}
            className="flex items-center gap-4 p-3 rounded-lg bg-secondary/30 hover:bg-secondary/50 transition-colors"
          >
            <div className={cn(
              'w-10 h-10 rounded-lg flex items-center justify-center font-bold text-sm',
              index === 0 && 'bg-primary/20 text-primary',
              index === 1 && 'bg-accent/20 text-accent',
              index === 2 && 'bg-warning/20 text-warning',
              index > 2 && 'bg-muted text-muted-foreground'
            )}>
              #{index + 1}
            </div>
            <div className="flex-1 min-w-0">
              <p className="font-medium text-foreground truncate">{item.name}</p>
              <p className="text-xs text-muted-foreground">{item.category}</p>
            </div>
            <div className="text-right">
              <p className="font-mono font-semibold text-foreground">
                {item.count.toLocaleString()}
              </p>
              <p className="text-xs text-muted-foreground">
                {variant === 'selling' ? 'sold' : 'units'}
              </p>
            </div>
          </div>
        ))}
      </div>
    </div>
  );
};
