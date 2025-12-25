import { useState } from 'react';
import { useQuery } from '@tanstack/react-query';
import { fetchRacks } from '@/lib/api';
import { Rack } from '@/types/warehouse';
import { cn } from '@/lib/utils';
import { RackDetailModal } from './RackDetailModal';
import { Button } from '@/components/ui/button';
import { Edit3, ZoomIn, ZoomOut, Move } from 'lucide-react';

interface WarehouseMapProps {
  onEditMode?: () => void;
}

export const WarehouseMap = ({ onEditMode }: WarehouseMapProps) => {
  const [selectedRack, setSelectedRack] = useState<Rack | null>(null);
  const [zoom, setZoom] = useState(1);

  const { data: racks = [] } = useQuery({
    queryKey: ['racks'],
    queryFn: fetchRacks
  });

  const totalParcels = racks.reduce((acc: number, rack: Rack) => 
    acc + rack.shelves.reduce((shelfAcc, shelf) => shelfAcc + shelf.parcels.length, 0), 0
  );

  const totalScanned = racks.reduce((acc: number, rack: Rack) => 
    acc + rack.shelves.reduce((shelfAcc, shelf) => 
      shelfAcc + shelf.parcels.filter(p => !p.isScannedMultipleTimes).length, 0), 0
  );

  return (
    <div className="bg-card border border-border rounded-xl overflow-hidden">
      {/* Map Header */}
      <div className="p-4 border-b border-border flex items-center justify-between">
        <div>
          <h3 className="font-semibold text-foreground">Warehouse Floor Plan</h3>
          <div className="flex items-center gap-4 mt-1 text-sm text-muted-foreground">
            <span>{racks.length} Racks</span>
            <span className="w-1 h-1 rounded-full bg-muted-foreground" />
            <span>{totalParcels} Parcels</span>
            <span className="w-1 h-1 rounded-full bg-muted-foreground" />
            <span className="text-success">{totalScanned} Scanned</span>
          </div>
        </div>
        <div className="flex items-center gap-2">
          <Button variant="ghost" size="icon" onClick={() => setZoom(z => Math.max(0.5, z - 0.1))}>
            <ZoomOut className="w-4 h-4" />
          </Button>
          <span className="text-sm font-mono text-muted-foreground w-12 text-center">
            {Math.round(zoom * 100)}%
          </span>
          <Button variant="ghost" size="icon" onClick={() => setZoom(z => Math.min(2, z + 0.1))}>
            <ZoomIn className="w-4 h-4" />
          </Button>
          <div className="w-px h-6 bg-border mx-2" />
          <Button variant="outline" size="sm" onClick={onEditMode} className="gap-2">
            <Edit3 className="w-4 h-4" />
            Edit Map
          </Button>
        </div>
      </div>

      {/* Map Canvas */}
      <div className="relative bg-industrial-dark p-8 min-h-[500px] overflow-auto">
        <div 
          className="relative mx-auto border-2 border-dashed border-border rounded-lg"
          style={{ 
            width: 350 * zoom, 
            height: 350 * zoom,
            transition: 'all 0.2s ease'
          }}
        >
          {/* Grid lines */}
          <div className="absolute inset-0 opacity-20">
            <div className="absolute inset-0" style={{
              backgroundImage: `
                linear-gradient(rgba(255,255,255,0.1) 1px, transparent 1px),
                linear-gradient(90deg, rgba(255,255,255,0.1) 1px, transparent 1px)
              `,
              backgroundSize: `${20 * zoom}px ${20 * zoom}px`
            }} />
          </div>

          {/* Entrance indicator */}
          <div 
            className="absolute bottom-0 left-1/2 -translate-x-1/2 translate-y-1/2 bg-primary text-primary-foreground px-3 py-1 rounded-full text-xs font-medium"
            style={{ transform: `translate(-50%, 50%) scale(${zoom})` }}
          >
            ENTRANCE
          </div>

          {/* Racks */}
          {racks.map((rack: Rack) => {
            const hasMultipleScans = rack.shelves.some(s => 
              s.parcels.some(p => p.isScannedMultipleTimes)
            );
            const parcelCount = rack.shelves.reduce((acc, s) => acc + s.parcels.length, 0);

            return (
              <button
                key={rack.id}
                onClick={() => setSelectedRack(rack)}
                className={cn(
                  'absolute rounded-md border-2 transition-all duration-200 flex flex-col items-center justify-center cursor-pointer hover:scale-105',
                  hasMultipleScans
                    ? 'bg-success/20 border-success shadow-[0_0_15px_rgba(34,197,94,0.3)]'
                    : 'bg-secondary/50 border-border hover:border-primary hover:shadow-[0_0_15px_rgba(245,158,11,0.3)]'
                )}
                style={{
                  left: rack.x * zoom,
                  top: rack.y * zoom,
                  width: rack.width * zoom,
                  height: rack.height * zoom,
                }}
              >
                <span className="text-xs font-bold text-foreground" style={{ fontSize: 10 * zoom }}>
                  {rack.name}
                </span>
                <span className="text-[8px] text-muted-foreground" style={{ fontSize: 8 * zoom }}>
                  {parcelCount} items
                </span>
              </button>
            );
          })}

          {/* Legend */}
          <div className="absolute top-2 right-2 bg-card/80 backdrop-blur-sm rounded-lg p-2 space-y-1">
            <div className="flex items-center gap-2 text-xs">
              <div className="w-3 h-3 rounded bg-secondary border border-border" />
              <span className="text-muted-foreground">Normal</span>
            </div>
            <div className="flex items-center gap-2 text-xs">
              <div className="w-3 h-3 rounded bg-success/20 border border-success" />
              <span className="text-muted-foreground">Duplicate Scan</span>
            </div>
          </div>
        </div>
      </div>

      {/* Rack Detail Modal */}
      {selectedRack && (
        <RackDetailModal
          rack={selectedRack}
          isOpen={!!selectedRack}
          onClose={() => setSelectedRack(null)}
        />
      )}
    </div>
  );
};
