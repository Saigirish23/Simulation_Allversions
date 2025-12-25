import { useState } from 'react';
import { DashboardLayout } from '@/components/layout/DashboardLayout';
import { WarehouseMap } from '@/components/warehouse/WarehouseMap';
import { MapEditor } from '@/components/warehouse/MapEditor';

const Warehouse = () => {
  const [isEditMode, setIsEditMode] = useState(false);

  return (
    <DashboardLayout title="Warehouse Map" subtitle="Interactive floor plan and rack management">
      {isEditMode ? (
        <MapEditor onClose={() => setIsEditMode(false)} />
      ) : (
        <WarehouseMap onEditMode={() => setIsEditMode(true)} />
      )}
    </DashboardLayout>
  );
};

export default Warehouse;
