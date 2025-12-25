import { useState } from 'react';
import { Dialog, DialogContent, DialogHeader, DialogTitle } from '@/components/ui/dialog';
import { Rack, Parcel } from '@/types/warehouse';
import { cn } from '@/lib/utils';
import { Package, CheckCircle2, AlertCircle, X } from 'lucide-react';
import { Button } from '@/components/ui/button';

interface RackDetailModalProps {
  rack: Rack;
  isOpen: boolean;
  onClose: () => void;
}

export const RackDetailModal = ({ rack, isOpen, onClose }: RackDetailModalProps) => {
  const [selectedParcel, setSelectedParcel] = useState<Parcel | null>(null);

  const totalParcels = rack.shelves.reduce((acc, shelf) => acc + shelf.parcels.length, 0);

  return (
    <Dialog open={isOpen} onOpenChange={onClose}>
      <DialogContent className="bg-card border-border max-w-4xl max-h-[80vh] overflow-hidden flex flex-col">
        <DialogHeader className="border-b border-border pb-4">
          <DialogTitle className="text-foreground flex items-center gap-3">
            <div className="p-2 rounded-lg bg-primary/10">
              <Package className="w-5 h-5 text-primary" />
            </div>
            <div>
              <span className="font-bold">Rack {rack.name}</span>
              <span className="text-sm text-muted-foreground ml-4">{totalParcels} parcels</span>
            </div>
          </DialogTitle>
        </DialogHeader>

        <div className="flex-1 overflow-auto py-4">
          <div className="flex gap-6">
            {/* Front View of Rack */}
            <div className="flex-1">
              <h4 className="text-sm font-medium text-muted-foreground mb-3">Front View</h4>
              <div className="bg-industrial-dark rounded-lg p-4 border border-border">
                <div className="space-y-2">
                  {[...rack.shelves].reverse().map((shelf) => (
                    <div key={shelf.id} className="flex items-center gap-2">
                      <span className="text-xs text-muted-foreground w-8">L{shelf.level}</span>
                      <div className="flex-1 h-16 bg-secondary/30 rounded border border-border flex items-center gap-2 p-2 overflow-x-auto">
                        {shelf.parcels.length === 0 ? (
                          <span className="text-xs text-muted-foreground italic">Empty</span>
                        ) : (
                          shelf.parcels.map((parcel) => (
                            <button
                              key={parcel.id}
                              onClick={() => setSelectedParcel(parcel)}
                              className={cn(
                                'relative w-12 h-12 rounded-md transition-all duration-200 flex items-center justify-center',
                                parcel.isScannedMultipleTimes
                                  ? 'bg-success/20 border-2 border-success shadow-[0_0_10px_rgba(34,197,94,0.3)]'
                                  : 'bg-amber-900/40 border-2 border-amber-700 hover:border-primary',
                                selectedParcel?.id === parcel.id && 'ring-2 ring-primary'
                              )}
                            >
                              <Package className="w-6 h-6 text-amber-600" />
                              {parcel.isScannedMultipleTimes && (
                                <CheckCircle2 className="absolute -top-1 -right-1 w-4 h-4 text-success" />
                              )}
                            </button>
                          ))
                        )}
                      </div>
                    </div>
                  ))}
                </div>
              </div>
            </div>

            {/* Parcel Details Panel */}
            <div className="w-80">
              <h4 className="text-sm font-medium text-muted-foreground mb-3">Parcel Details</h4>
              {selectedParcel ? (
                <div className="bg-secondary/30 rounded-lg border border-border p-4 space-y-4">
                  <div className="flex items-center justify-between">
                    <span className="text-xs font-mono text-muted-foreground">
                      QR: {selectedParcel.qrCode}
                    </span>
                    {selectedParcel.isScannedMultipleTimes && (
                      <span className="flex items-center gap-1 text-xs text-success">
                        <CheckCircle2 className="w-3 h-3" />
                        Verified
                      </span>
                    )}
                  </div>

                  <div>
                    <h5 className="font-semibold text-foreground">{selectedParcel.data.productName}</h5>
                    <p className="text-sm text-muted-foreground">SKU: {selectedParcel.data.sku}</p>
                  </div>

                  <div className="grid grid-cols-2 gap-3 text-sm">
                    <div>
                      <p className="text-muted-foreground">Weight</p>
                      <p className="font-mono text-foreground">{selectedParcel.data.weight}</p>
                    </div>
                    <div>
                      <p className="text-muted-foreground">Dimensions</p>
                      <p className="font-mono text-foreground">{selectedParcel.data.dimensions}</p>
                    </div>
                    <div>
                      <p className="text-muted-foreground">Destination</p>
                      <p className="text-foreground">{selectedParcel.data.destination}</p>
                    </div>
                    <div>
                      <p className="text-muted-foreground">Priority</p>
                      <span className={cn(
                        'px-2 py-0.5 rounded text-xs font-medium',
                        selectedParcel.data.priority === 'High' && 'bg-destructive/10 text-destructive',
                        selectedParcel.data.priority === 'Medium' && 'bg-warning/10 text-warning',
                        selectedParcel.data.priority === 'Low' && 'bg-muted text-muted-foreground'
                      )}>
                        {selectedParcel.data.priority}
                      </span>
                    </div>
                  </div>

                  <div>
                    <p className="text-muted-foreground text-sm mb-1">Contents</p>
                    <div className="flex flex-wrap gap-1">
                      {selectedParcel.data.contents.map((item, i) => (
                        <span key={i} className="px-2 py-1 bg-secondary rounded text-xs text-foreground">
                          {item}
                        </span>
                      ))}
                    </div>
                  </div>

                  <div className="pt-2 border-t border-border">
                    <p className="text-xs text-muted-foreground">
                      Scanned: {new Date(selectedParcel.scannedAt).toLocaleString()}
                    </p>
                  </div>

                  {/* JSON Data Preview */}
                  <div>
                    <p className="text-xs text-muted-foreground mb-1">Raw JSON Data</p>
                    <pre className="bg-industrial-dark p-2 rounded text-xs font-mono text-accent overflow-auto max-h-32">
                      {JSON.stringify(selectedParcel.data, null, 2)}
                    </pre>
                  </div>
                </div>
              ) : (
                <div className="bg-secondary/20 rounded-lg border border-dashed border-border p-8 text-center">
                  <Package className="w-8 h-8 mx-auto text-muted-foreground mb-2" />
                  <p className="text-sm text-muted-foreground">Select a parcel to view details</p>
                </div>
              )}
            </div>
          </div>
        </div>
      </DialogContent>
    </Dialog>
  );
};
