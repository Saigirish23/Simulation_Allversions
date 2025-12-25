import { useState, useEffect } from 'react';
import { useQuery } from '@tanstack/react-query';
import { fetchWarehouses, fetchOperators } from '@/lib/api';
import { DashboardLayout } from '@/components/layout/DashboardLayout';
import { Button } from '@/components/ui/button';
import { Warehouse, Operator } from '@/types/warehouse';
import { cn } from '@/lib/utils';
import { 
  Building2, 
  User, 
  Plus, 
  MapPin, 
  Mail, 
  Phone, 
  BadgeCheck, 
  Pencil,
  Trash2,
} from 'lucide-react';
import { Dialog, DialogContent, DialogHeader, DialogTitle, DialogTrigger } from '@/components/ui/dialog';
import { useToast } from '@/hooks/use-toast';

const Account = () => {
  const { data: initialWarehouses = [] } = useQuery({ queryKey: ['warehouses'], queryFn: fetchWarehouses });
  const { data: initialOperators = [] } = useQuery({ queryKey: ['operators'], queryFn: fetchOperators });

  const [warehouses, setWarehouses] = useState<Warehouse[]>([]);
  const [operators, setOperators] = useState<Operator[]>([]);
  const [selectedWarehouse, setSelectedWarehouse] = useState<string>('');
  
  useEffect(() => {
    if (initialWarehouses.length > 0) {
        setWarehouses(initialWarehouses);
        if (!selectedWarehouse) setSelectedWarehouse(initialWarehouses[0].id);
    }
  }, [initialWarehouses]);

  useEffect(() => {
    if (initialOperators.length > 0) setOperators(initialOperators);
  }, [initialOperators]);

  const [isAddingWarehouse, setIsAddingWarehouse] = useState(false);
  const [isAddingOperator, setIsAddingOperator] = useState(false);
  const { toast } = useToast();

  const [newWarehouse, setNewWarehouse] = useState({ name: '', city: '', location: '', warehouseNo: '' });
  const [newOperator, setNewOperator] = useState({ name: '', employeeId: '', role: '', email: '', phone: '' });

  const filteredOperators = operators.filter(op => op.warehouseId === selectedWarehouse);

  const handleAddWarehouse = () => {
    const warehouse: Warehouse = {
      id: Date.now().toString(),
      ...newWarehouse,
    };
    setWarehouses([...warehouses, warehouse]);
    setNewWarehouse({ name: '', city: '', location: '', warehouseNo: '' });
    setIsAddingWarehouse(false);
    toast({ title: 'Warehouse Added', description: `${warehouse.name} has been added successfully.` });
  };

  const handleAddOperator = () => {
    const operator: Operator = {
      id: Date.now().toString(),
      warehouseId: selectedWarehouse,
      ...newOperator,
    };
    setOperators([...operators, operator]);
    setNewOperator({ name: '', employeeId: '', role: '', email: '', phone: '' });
    setIsAddingOperator(false);
    toast({ title: 'Operator Added', description: `${operator.name} has been added to the team.` });
  };

  const currentWarehouse = warehouses.find(w => w.id === selectedWarehouse);

  return (
    <DashboardLayout title="Account Management" subtitle="Manage warehouses and operators">
      <div className="grid grid-cols-1 lg:grid-cols-3 gap-6">
        {/* Warehouses Panel */}
        <div className="lg:col-span-1">
          <div className="bg-card border border-border rounded-xl overflow-hidden">
            <div className="p-4 border-b border-border flex items-center justify-between">
              <div className="flex items-center gap-2">
                <Building2 className="w-5 h-5 text-primary" />
                <h3 className="font-semibold text-foreground">Warehouses</h3>
              </div>
              <Dialog open={isAddingWarehouse} onOpenChange={setIsAddingWarehouse}>
                <DialogTrigger asChild>
                  <Button variant="ghost" size="icon">
                    <Plus className="w-4 h-4" />
                  </Button>
                </DialogTrigger>
                <DialogContent className="bg-card border-border">
                  <DialogHeader>
                    <DialogTitle className="text-foreground">Add New Warehouse</DialogTitle>
                  </DialogHeader>
                  <div className="space-y-4 py-4">
                    <div>
                      <label className="text-sm text-muted-foreground">Warehouse Name</label>
                      <input
                        type="text"
                        value={newWarehouse.name}
                        onChange={(e) => setNewWarehouse({ ...newWarehouse, name: e.target.value })}
                        className="w-full mt-1 h-10 px-4 rounded-lg bg-secondary border border-border text-foreground"
                        placeholder="Central Hub"
                      />
                    </div>
                    <div>
                      <label className="text-sm text-muted-foreground">City</label>
                      <input
                        type="text"
                        value={newWarehouse.city}
                        onChange={(e) => setNewWarehouse({ ...newWarehouse, city: e.target.value })}
                        className="w-full mt-1 h-10 px-4 rounded-lg bg-secondary border border-border text-foreground"
                        placeholder="New York"
                      />
                    </div>
                    <div>
                      <label className="text-sm text-muted-foreground">Location</label>
                      <input
                        type="text"
                        value={newWarehouse.location}
                        onChange={(e) => setNewWarehouse({ ...newWarehouse, location: e.target.value })}
                        className="w-full mt-1 h-10 px-4 rounded-lg bg-secondary border border-border text-foreground"
                        placeholder="123 Industrial Ave"
                      />
                    </div>
                    <div>
                      <label className="text-sm text-muted-foreground">Warehouse Number</label>
                      <input
                        type="text"
                        value={newWarehouse.warehouseNo}
                        onChange={(e) => setNewWarehouse({ ...newWarehouse, warehouseNo: e.target.value })}
                        className="w-full mt-1 h-10 px-4 rounded-lg bg-secondary border border-border text-foreground"
                        placeholder="WH-001"
                      />
                    </div>
                    <Button onClick={handleAddWarehouse} className="w-full" variant="industrial">
                      Add Warehouse
                    </Button>
                  </div>
                </DialogContent>
              </Dialog>
            </div>
            <div className="p-2 space-y-1 max-h-[400px] overflow-y-auto scrollbar-thin">
              {warehouses.map((warehouse) => (
                <button
                  key={warehouse.id}
                  onClick={() => setSelectedWarehouse(warehouse.id)}
                  className={cn(
                    'w-full p-3 rounded-lg text-left transition-colors',
                    selectedWarehouse === warehouse.id
                      ? 'bg-primary/10 border border-primary/30'
                      : 'hover:bg-secondary'
                  )}
                >
                  <div className="flex items-center justify-between">
                    <span className="font-medium text-foreground">{warehouse.name}</span>
                    <span className="text-xs font-mono text-muted-foreground">{warehouse.warehouseNo}</span>
                  </div>
                  <div className="flex items-center gap-1 mt-1 text-sm text-muted-foreground">
                    <MapPin className="w-3 h-3" />
                    {warehouse.city}
                  </div>
                </button>
              ))}
            </div>
          </div>
        </div>

        {/* Main Content */}
        <div className="lg:col-span-2 space-y-6">
          {/* Warehouse Details */}
          {currentWarehouse && (
            <div className="bg-card border border-border rounded-xl p-6">
              <div className="flex items-start justify-between mb-6">
                <div>
                  <h3 className="text-xl font-bold text-foreground">{currentWarehouse.name}</h3>
                  <p className="text-muted-foreground">{currentWarehouse.location}</p>
                </div>
                <div className="flex items-center gap-2">
                  <Button variant="outline" size="sm" className="gap-2">
                    <Pencil className="w-4 h-4" />
                    Edit
                  </Button>
                </div>
              </div>
              <div className="grid grid-cols-3 gap-4">
                <div className="bg-secondary/30 rounded-lg p-4">
                  <p className="text-sm text-muted-foreground">Warehouse No.</p>
                  <p className="text-lg font-mono font-bold text-foreground">{currentWarehouse.warehouseNo}</p>
                </div>
                <div className="bg-secondary/30 rounded-lg p-4">
                  <p className="text-sm text-muted-foreground">City</p>
                  <p className="text-lg font-bold text-foreground">{currentWarehouse.city}</p>
                </div>
                <div className="bg-secondary/30 rounded-lg p-4">
                  <p className="text-sm text-muted-foreground">Operators</p>
                  <p className="text-lg font-bold text-foreground">{filteredOperators.length}</p>
                </div>
              </div>
            </div>
          )}

          {/* Operators */}
          <div className="bg-card border border-border rounded-xl overflow-hidden">
            <div className="p-4 border-b border-border flex items-center justify-between">
              <div className="flex items-center gap-2">
                <User className="w-5 h-5 text-accent" />
                <h3 className="font-semibold text-foreground">Operators</h3>
              </div>
              <Dialog open={isAddingOperator} onOpenChange={setIsAddingOperator}>
                <DialogTrigger asChild>
                  <Button variant="outline" size="sm" className="gap-2">
                    <Plus className="w-4 h-4" />
                    Add Operator
                  </Button>
                </DialogTrigger>
                <DialogContent className="bg-card border-border">
                  <DialogHeader>
                    <DialogTitle className="text-foreground">Add New Operator</DialogTitle>
                  </DialogHeader>
                  <div className="space-y-4 py-4">
                    <div>
                      <label className="text-sm text-muted-foreground">Full Name</label>
                      <input
                        type="text"
                        value={newOperator.name}
                        onChange={(e) => setNewOperator({ ...newOperator, name: e.target.value })}
                        className="w-full mt-1 h-10 px-4 rounded-lg bg-secondary border border-border text-foreground"
                        placeholder="John Smith"
                      />
                    </div>
                    <div>
                      <label className="text-sm text-muted-foreground">Employee ID</label>
                      <input
                        type="text"
                        value={newOperator.employeeId}
                        onChange={(e) => setNewOperator({ ...newOperator, employeeId: e.target.value })}
                        className="w-full mt-1 h-10 px-4 rounded-lg bg-secondary border border-border text-foreground"
                        placeholder="EMP-001"
                      />
                    </div>
                    <div>
                      <label className="text-sm text-muted-foreground">Role</label>
                      <input
                        type="text"
                        value={newOperator.role}
                        onChange={(e) => setNewOperator({ ...newOperator, role: e.target.value })}
                        className="w-full mt-1 h-10 px-4 rounded-lg bg-secondary border border-border text-foreground"
                        placeholder="Operator"
                      />
                    </div>
                    <div>
                      <label className="text-sm text-muted-foreground">Email</label>
                      <input
                        type="email"
                        value={newOperator.email}
                        onChange={(e) => setNewOperator({ ...newOperator, email: e.target.value })}
                        className="w-full mt-1 h-10 px-4 rounded-lg bg-secondary border border-border text-foreground"
                        placeholder="john@warehouse.com"
                      />
                    </div>
                    <div>
                      <label className="text-sm text-muted-foreground">Phone</label>
                      <input
                        type="tel"
                        value={newOperator.phone}
                        onChange={(e) => setNewOperator({ ...newOperator, phone: e.target.value })}
                        className="w-full mt-1 h-10 px-4 rounded-lg bg-secondary border border-border text-foreground"
                        placeholder="+1 555-0100"
                      />
                    </div>
                    <Button onClick={handleAddOperator} className="w-full" variant="industrial">
                      Add Operator
                    </Button>
                  </div>
                </DialogContent>
              </Dialog>
            </div>
            <div className="p-4 space-y-3">
              {filteredOperators.length === 0 ? (
                <p className="text-center text-muted-foreground py-8">No operators assigned to this warehouse</p>
              ) : (
                filteredOperators.map((operator) => (
                  <div key={operator.id} className="flex items-center gap-4 p-4 rounded-lg bg-secondary/30 border border-border">
                    <div className="w-12 h-12 rounded-full bg-gradient-primary flex items-center justify-center">
                      <span className="text-lg font-bold text-primary-foreground">
                        {operator.name.split(' ').map(n => n[0]).join('')}
                      </span>
                    </div>
                    <div className="flex-1">
                      <div className="flex items-center gap-2">
                        <h4 className="font-semibold text-foreground">{operator.name}</h4>
                        <span className="px-2 py-0.5 rounded bg-primary/10 text-primary text-xs font-medium">
                          {operator.role}
                        </span>
                      </div>
                      <div className="flex items-center gap-4 mt-1 text-sm text-muted-foreground">
                        <span className="flex items-center gap-1">
                          <BadgeCheck className="w-3 h-3" />
                          {operator.employeeId}
                        </span>
                        <span className="flex items-center gap-1">
                          <Mail className="w-3 h-3" />
                          {operator.email}
                        </span>
                        <span className="flex items-center gap-1">
                          <Phone className="w-3 h-3" />
                          {operator.phone}
                        </span>
                      </div>
                    </div>
                    <div className="flex items-center gap-2">
                      <Button variant="ghost" size="icon">
                        <Pencil className="w-4 h-4" />
                      </Button>
                      <Button variant="ghost" size="icon" className="text-destructive">
                        <Trash2 className="w-4 h-4" />
                      </Button>
                    </div>
                  </div>
                ))
              )}
            </div>
          </div>
        </div>
      </div>
    </DashboardLayout>
  );
};

export default Account;
