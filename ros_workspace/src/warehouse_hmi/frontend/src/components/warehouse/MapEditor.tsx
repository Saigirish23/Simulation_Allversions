import { useState, useEffect } from 'react';
import { useQuery } from '@tanstack/react-query';
import { fetchRacks } from '@/lib/api';
import { Button } from '@/components/ui/button';
import { Plus, Save, X, Move, Trash2 } from 'lucide-react';
import { useToast } from '@/hooks/use-toast';

interface MapEditorProps {
  onClose: () => void;
}

interface EditableRack {
  id: string;
  name: string;
  x: number;
  y: number;
  width: number;
  height: number;
}

export const MapEditor = ({ onClose }: MapEditorProps) => {
  const { data: initialRacks = [] } = useQuery({
    queryKey: ['racks'],
    queryFn: fetchRacks
  });

  const [racks, setRacks] = useState<EditableRack[]>([]);

  useEffect(() => {
    if (initialRacks.length > 0) {
      setRacks(initialRacks.map((r: any) => ({ id: r.id, name: r.name, x: r.x, y: r.y, width: r.width, height: r.height })));
    }
  }, [initialRacks]);

  const [selectedRack, setSelectedRack] = useState<string | null>(null);
  const [isDragging, setIsDragging] = useState(false);
  const { toast } = useToast();

  const addNewRack = () => {
    const newRack: EditableRack = {
      id: `rack-${Date.now()}`,
      name: `NEW-${racks.length + 1}`,
      x: 50,
      y: 50,
      width: 100,
      height: 40,
    };
    setRacks([...racks, newRack]);
    setSelectedRack(newRack.id);
  };

  const deleteRack = (id: string) => {
    setRacks(racks.filter(r => r.id !== id));
    setSelectedRack(null);
  };

  const handleSave = () => {
    toast({
      title: 'Map Saved',
      description: 'Warehouse layout has been updated successfully.',
    });
    onClose();
  };

  const handleDrag = (id: string, e: React.MouseEvent) => {
    if (!isDragging) return;
    
    const container = e.currentTarget.parentElement;
    if (!container) return;
    
    const rect = container.getBoundingClientRect();
    const x = e.clientX - rect.left - 50;
    const y = e.clientY - rect.top - 20;
    
    setRacks(racks.map(r => 
      r.id === id ? { ...r, x: Math.max(0, Math.min(250, x)), y: Math.max(0, Math.min(310, y)) } : r
    ));
  };

  return (
    <div className="bg-card border border-border rounded-xl overflow-hidden">
      {/* Editor Header */}
      <div className="p-4 border-b border-border flex items-center justify-between bg-warning/5">
        <div className="flex items-center gap-3">
          <div className="p-2 rounded-lg bg-warning/10">
            <Move className="w-5 h-5 text-warning" />
          </div>
          <div>
            <h3 className="font-semibold text-foreground">Edit Mode</h3>
            <p className="text-sm text-muted-foreground">Drag racks to reposition, click to select</p>
          </div>
        </div>
        <div className="flex items-center gap-2">
          <Button variant="outline" size="sm" onClick={addNewRack} className="gap-2">
            <Plus className="w-4 h-4" />
            Add Rack
          </Button>
          <Button variant="industrial" size="sm" onClick={handleSave} className="gap-2">
            <Save className="w-4 h-4" />
            Save Changes
          </Button>
          <Button variant="ghost" size="icon" onClick={onClose}>
            <X className="w-4 h-4" />
          </Button>
        </div>
      </div>

      <div className="flex">
        {/* Map Canvas */}
        <div className="flex-1 relative bg-industrial-dark p-8 min-h-[500px]">
          <div 
            className="relative mx-auto border-2 border-dashed border-warning/50 rounded-lg"
            style={{ width: 350, height: 350 }}
          >
            {/* Grid */}
            <div className="absolute inset-0 opacity-30">
              <div className="absolute inset-0" style={{
                backgroundImage: `
                  linear-gradient(rgba(245,158,11,0.2) 1px, transparent 1px),
                  linear-gradient(90deg, rgba(245,158,11,0.2) 1px, transparent 1px)
                `,
                backgroundSize: '20px 20px'
              }} />
            </div>

            {/* Editable Racks */}
            {racks.map((rack) => (
              <div
                key={rack.id}
                onClick={() => setSelectedRack(rack.id)}
                onMouseDown={() => setIsDragging(true)}
                onMouseUp={() => setIsDragging(false)}
                onMouseMove={(e) => handleDrag(rack.id, e)}
                onMouseLeave={() => setIsDragging(false)}
                className={`absolute rounded-md border-2 transition-all duration-100 flex flex-col items-center justify-center cursor-move ${
                  selectedRack === rack.id
                    ? 'bg-primary/30 border-primary shadow-[0_0_20px_rgba(245,158,11,0.4)]'
                    : 'bg-secondary/50 border-border hover:border-warning'
                }`}
                style={{
                  left: rack.x,
                  top: rack.y,
                  width: rack.width,
                  height: rack.height,
                }}
              >
                <span className="text-xs font-bold text-foreground">{rack.name}</span>
              </div>
            ))}
          </div>
        </div>

        {/* Properties Panel */}
        <div className="w-64 border-l border-border p-4 bg-card">
          <h4 className="font-medium text-foreground mb-4">Properties</h4>
          
          {selectedRack ? (
            <div className="space-y-4">
              {(() => {
                const rack = racks.find(r => r.id === selectedRack);
                if (!rack) return null;
                
                return (
                  <>
                    <div>
                      <label className="text-xs text-muted-foreground">Name</label>
                      <input
                        type="text"
                        value={rack.name}
                        onChange={(e) => setRacks(racks.map(r => 
                          r.id === selectedRack ? { ...r, name: e.target.value } : r
                        ))}
                        className="w-full mt-1 h-9 px-3 rounded-md bg-secondary border border-border text-foreground text-sm"
                      />
                    </div>
                    <div className="grid grid-cols-2 gap-2">
                      <div>
                        <label className="text-xs text-muted-foreground">X Position</label>
                        <input
                          type="number"
                          value={rack.x}
                          onChange={(e) => setRacks(racks.map(r => 
                            r.id === selectedRack ? { ...r, x: Number(e.target.value) } : r
                          ))}
                          className="w-full mt-1 h-9 px-3 rounded-md bg-secondary border border-border text-foreground text-sm font-mono"
                        />
                      </div>
                      <div>
                        <label className="text-xs text-muted-foreground">Y Position</label>
                        <input
                          type="number"
                          value={rack.y}
                          onChange={(e) => setRacks(racks.map(r => 
                            r.id === selectedRack ? { ...r, y: Number(e.target.value) } : r
                          ))}
                          className="w-full mt-1 h-9 px-3 rounded-md bg-secondary border border-border text-foreground text-sm font-mono"
                        />
                      </div>
                    </div>
                    <div className="grid grid-cols-2 gap-2">
                      <div>
                        <label className="text-xs text-muted-foreground">Width</label>
                        <input
                          type="number"
                          value={rack.width}
                          onChange={(e) => setRacks(racks.map(r => 
                            r.id === selectedRack ? { ...r, width: Number(e.target.value) } : r
                          ))}
                          className="w-full mt-1 h-9 px-3 rounded-md bg-secondary border border-border text-foreground text-sm font-mono"
                        />
                      </div>
                      <div>
                        <label className="text-xs text-muted-foreground">Height</label>
                        <input
                          type="number"
                          value={rack.height}
                          onChange={(e) => setRacks(racks.map(r => 
                            r.id === selectedRack ? { ...r, height: Number(e.target.value) } : r
                          ))}
                          className="w-full mt-1 h-9 px-3 rounded-md bg-secondary border border-border text-foreground text-sm font-mono"
                        />
                      </div>
                    </div>
                    <Button
                      variant="danger"
                      size="sm"
                      onClick={() => deleteRack(selectedRack)}
                      className="w-full gap-2"
                    >
                      <Trash2 className="w-4 h-4" />
                      Delete Rack
                    </Button>
                  </>
                );
              })()}
            </div>
          ) : (
            <p className="text-sm text-muted-foreground">Select a rack to edit its properties</p>
          )}
        </div>
      </div>
    </div>
  );
};
