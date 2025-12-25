export interface Warehouse {
  id: string;
  name: string;
  city: string;
  location: string;
  warehouseNo: string;
}

export interface Operator {
  id: string;
  name: string;
  employeeId: string;
  warehouseId: string;
  avatar?: string;
  role: string;
  email: string;
  phone: string;
}

export interface Rack {
  id: string;
  name: string;
  x: number;
  y: number;
  width: number;
  height: number;
  shelves: Shelf[];
}

export interface Shelf {
  id: string;
  level: number;
  parcels: Parcel[];
}

export interface Parcel {
  id: string;
  qrCode: string;
  scannedAt: string;
  isScannedMultipleTimes: boolean;
  data: ParcelData;
}

export interface ParcelData {
  productName: string;
  sku: string;
  weight: string;
  dimensions: string;
  destination: string;
  priority: string;
  contents: string[];
}

export interface SalesData {
  date: string;
  sales: number;
  orders: number;
}

export interface TopItem {
  id: string;
  name: string;
  image: string;
  count: number;
  category: string;
}

export interface RobotStatus {
  battery: number;
  isOnline: boolean;
  wifiConnected: boolean;
  wifiNetwork: string;
  lastCalibration: string;
  maintenanceItems: MaintenanceItem[];
}

export interface MaintenanceItem {
  id: string;
  name: string;
  status: 'ok' | 'warning' | 'critical';
  lastChecked: string;
  nextDue: string;
}

export interface IncomingOrder {
  id: string;
  expectedAt: string;
  items: number;
  source: string;
  status: 'pending' | 'in-transit' | 'arriving';
}

export interface OutgoingOrder {
  id: string;
  scheduledFor: string;
  items: number;
  destination: string;
  status: 'pending' | 'loading' | 'dispatched';
}
