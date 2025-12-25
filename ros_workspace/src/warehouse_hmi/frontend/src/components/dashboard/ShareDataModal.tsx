import { useState } from 'react';
import { Dialog, DialogContent, DialogHeader, DialogTitle, DialogTrigger } from '@/components/ui/dialog';
import { Button } from '@/components/ui/button';
import { Share2, Mail, Check } from 'lucide-react';
import { useToast } from '@/hooks/use-toast';

export const ShareDataModal = () => {
  const [selectedData, setSelectedData] = useState<string[]>(['sales', 'inventory']);
  const [email, setEmail] = useState('');
  const [isOpen, setIsOpen] = useState(false);
  const { toast } = useToast();

  const dataOptions = [
    { id: 'sales', label: 'Sales Analytics' },
    { id: 'inventory', label: 'Inventory Levels' },
    { id: 'topSelling', label: 'Top Selling Items' },
    { id: 'orders', label: 'Order History' },
    { id: 'warehouse', label: 'Warehouse Map' },
  ];

  const toggleDataOption = (id: string) => {
    setSelectedData(prev => 
      prev.includes(id) ? prev.filter(d => d !== id) : [...prev, id]
    );
  };

  const handleShare = () => {
    if (!email) {
      toast({
        title: 'Email Required',
        description: 'Please enter a valid email address.',
        variant: 'destructive',
      });
      return;
    }

    toast({
      title: 'Report Shared',
      description: `Data report sent to ${email}`,
    });
    setIsOpen(false);
    setEmail('');
  };

  return (
    <Dialog open={isOpen} onOpenChange={setIsOpen}>
      <DialogTrigger asChild>
        <Button variant="outline" className="gap-2">
          <Share2 className="w-4 h-4" />
          Share Data
        </Button>
      </DialogTrigger>
      <DialogContent className="bg-card border-border">
        <DialogHeader>
          <DialogTitle className="text-foreground">Share with Analytics Team</DialogTitle>
        </DialogHeader>
        
        <div className="space-y-4 py-4">
          <div>
            <label className="text-sm font-medium text-foreground mb-2 block">Select Data to Share</label>
            <div className="space-y-2">
              {dataOptions.map(option => (
                <button
                  key={option.id}
                  onClick={() => toggleDataOption(option.id)}
                  className={`w-full flex items-center justify-between p-3 rounded-lg border transition-colors ${
                    selectedData.includes(option.id)
                      ? 'bg-primary/10 border-primary/30 text-foreground'
                      : 'bg-secondary/30 border-border text-muted-foreground hover:bg-secondary/50'
                  }`}
                >
                  <span>{option.label}</span>
                  {selectedData.includes(option.id) && <Check className="w-4 h-4 text-primary" />}
                </button>
              ))}
            </div>
          </div>

          <div>
            <label className="text-sm font-medium text-foreground mb-2 block">Recipient Email</label>
            <div className="relative">
              <Mail className="absolute left-3 top-1/2 -translate-y-1/2 w-4 h-4 text-muted-foreground" />
              <input
                type="email"
                value={email}
                onChange={(e) => setEmail(e.target.value)}
                placeholder="analyst@company.com"
                className="w-full h-10 pl-10 pr-4 rounded-lg bg-secondary border border-border text-foreground placeholder:text-muted-foreground focus:outline-none focus:ring-2 focus:ring-primary/50"
              />
            </div>
          </div>

          <Button onClick={handleShare} className="w-full" variant="industrial">
            Send Report
          </Button>
        </div>
      </DialogContent>
    </Dialog>
  );
};
