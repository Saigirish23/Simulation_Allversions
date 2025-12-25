const express = require('express');
const cors = require('cors');
const bodyParser = require('body-parser');

const app = express();
const PORT = 3001;

app.use(cors());
app.use(bodyParser.json());

// --- Mock Data (Ported from src/data/mockData.ts) ---

const mockWarehouses = [
  { id: '1', name: 'Central Hub', city: 'New York', location: '123 Industrial Ave', warehouseNo: 'WH-001' },
  { id: '2', name: 'West Distribution', city: 'Los Angeles', location: '456 Logistics Blvd', warehouseNo: 'WH-002' },
  { id: '3', name: 'Midwest Center', city: 'Chicago', location: '789 Storage Lane', warehouseNo: 'WH-003' },
];

const mockOperators = [
  { id: '1', name: 'John Mitchell', employeeId: 'EMP-001', warehouseId: '1', role: 'Supervisor', email: 'john.m@warehouse.com', phone: '+1 555-0101' },
  { id: '2', name: 'Sarah Chen', employeeId: 'EMP-002', warehouseId: '1', role: 'Operator', email: 'sarah.c@warehouse.com', phone: '+1 555-0102' },
  { id: '3', name: 'Mike Johnson', employeeId: 'EMP-003', warehouseId: '2', role: 'Operator', email: 'mike.j@warehouse.com', phone: '+1 555-0103' },
];

const mockRacks = [
  {
    id: 'rack-1',
    name: 'A-01',
    x: 50,
    y: 80,
    width: 100,
    height: 40,
    shelves: [
      { id: 's1', level: 1, parcels: [
        { id: 'p1', qrCode: 'QR-001', scannedAt: '2024-01-15T10:30:00', isScannedMultipleTimes: false, data: { productName: 'Electronics Kit', sku: 'EK-001', weight: '2.5kg', dimensions: '30x20x15cm', destination: 'Store #42', priority: 'High', contents: ['Microcontroller', 'Sensors', 'Cables'] }},
        { id: 'p2', qrCode: 'QR-002', scannedAt: '2024-01-15T10:32:00', isScannedMultipleTimes: true, data: { productName: 'Tool Set', sku: 'TS-002', weight: '5kg', dimensions: '40x30x20cm', destination: 'Store #15', priority: 'Medium', contents: ['Wrench Set', 'Screwdrivers', 'Pliers'] }},
      ]},
      { id: 's2', level: 2, parcels: [
        { id: 'p3', qrCode: 'QR-003', scannedAt: '2024-01-15T11:00:00', isScannedMultipleTimes: false, data: { productName: 'Safety Equipment', sku: 'SE-003', weight: '3kg', dimensions: '35x25x20cm', destination: 'Store #28', priority: 'High', contents: ['Helmets', 'Gloves', 'Goggles'] }},
      ]},
      { id: 's3', level: 3, parcels: [
        { id: 'p4', qrCode: 'QR-004', scannedAt: '2024-01-15T11:15:00', isScannedMultipleTimes: false, data: { productName: 'Industrial Parts', sku: 'IP-004', weight: '8kg', dimensions: '50x40x30cm', destination: 'Factory #3', priority: 'Low', contents: ['Bearings', 'Bolts', 'Washers'] }},
        { id: 'p5', qrCode: 'QR-005', scannedAt: '2024-01-15T11:20:00', isScannedMultipleTimes: false, data: { productName: 'Packaging Materials', sku: 'PM-005', weight: '1kg', dimensions: '20x20x10cm', destination: 'Store #42', priority: 'Low', contents: ['Boxes', 'Tape', 'Labels'] }},
      ]},
    ],
  },
  {
    id: 'rack-2',
    name: 'A-02',
    x: 170,
    y: 80,
    width: 100,
    height: 40,
    shelves: [
      { id: 's4', level: 1, parcels: [
        { id: 'p6', qrCode: 'QR-006', scannedAt: '2024-01-15T12:00:00', isScannedMultipleTimes: false, data: { productName: 'Motor Assembly', sku: 'MA-006', weight: '12kg', dimensions: '60x40x40cm', destination: 'Factory #1', priority: 'High', contents: ['Motor', 'Controller', 'Wiring'] }},
      ]},
      { id: 's5', level: 2, parcels: [] },
      { id: 's6', level: 3, parcels: [
        { id: 'p7', qrCode: 'QR-007', scannedAt: '2024-01-15T12:30:00', isScannedMultipleTimes: true, data: { productName: 'Sensors Pack', sku: 'SP-007', weight: '0.5kg', dimensions: '15x10x5cm', destination: 'Lab #2', priority: 'High', contents: ['Temperature', 'Humidity', 'Pressure'] }},
      ]},
    ],
  },
  {
    id: 'rack-3',
    name: 'B-01',
    x: 50,
    y: 160,
    width: 100,
    height: 40,
    shelves: [
      { id: 's7', level: 1, parcels: [
        { id: 'p8', qrCode: 'QR-008', scannedAt: '2024-01-15T13:00:00', isScannedMultipleTimes: false, data: { productName: 'Cables Bundle', sku: 'CB-008', weight: '4kg', dimensions: '45x30x25cm', destination: 'Store #55', priority: 'Medium', contents: ['Power Cables', 'Data Cables', 'Connectors'] }},
      ]},
      { id: 's8', level: 2, parcels: [
        { id: 'p9', qrCode: 'QR-009', scannedAt: '2024-01-15T13:15:00', isScannedMultipleTimes: false, data: { productName: 'Circuit Boards', sku: 'CB-009', weight: '1.5kg', dimensions: '25x20x10cm', destination: 'Factory #2', priority: 'High', contents: ['PCBs', 'Components', 'Solder'] }},
        { id: 'p10', qrCode: 'QR-010', scannedAt: '2024-01-15T13:20:00', isScannedMultipleTimes: false, data: { productName: 'Display Units', sku: 'DU-010', weight: '3kg', dimensions: '35x25x15cm', destination: 'Store #18', priority: 'Medium', contents: ['LCD Screens', 'Controllers', 'Stands'] }},
      ]},
      { id: 's9', level: 3, parcels: [] },
    ],
  },
  {
    id: 'rack-4',
    name: 'B-02',
    x: 170,
    y: 160,
    width: 100,
    height: 40,
    shelves: [
      { id: 's10', level: 1, parcels: [] },
      { id: 's11', level: 2, parcels: [
        { id: 'p11', qrCode: 'QR-011', scannedAt: '2024-01-15T14:00:00', isScannedMultipleTimes: false, data: { productName: 'Power Supply', sku: 'PS-011', weight: '6kg', dimensions: '40x30x20cm', destination: 'Factory #4', priority: 'High', contents: ['PSU Units', 'Cables', 'Adapters'] }},
      ]},
      { id: 's12', level: 3, parcels: [
        { id: 'p12', qrCode: 'QR-012', scannedAt: '2024-01-15T14:30:00', isScannedMultipleTimes: false, data: { productName: 'Mechanical Parts', sku: 'MP-012', weight: '10kg', dimensions: '55x45x35cm', destination: 'Store #33', priority: 'Low', contents: ['Gears', 'Springs', 'Shafts'] }},
      ]},
    ],
  },
  {
    id: 'rack-5',
    name: 'C-01',
    x: 50,
    y: 240,
    width: 100,
    height: 40,
    shelves: [
      { id: 's13', level: 1, parcels: [
        { id: 'p13', qrCode: 'QR-013', scannedAt: '2024-01-15T15:00:00', isScannedMultipleTimes: false, data: { productName: 'Pneumatic Tools', sku: 'PT-013', weight: '7kg', dimensions: '50x35x25cm', destination: 'Factory #1', priority: 'Medium', contents: ['Air Compressor', 'Hoses', 'Attachments'] }},
      ]},
      { id: 's14', level: 2, parcels: [] },
      { id: 's15', level: 3, parcels: [
        { id: 'p14', qrCode: 'QR-014', scannedAt: '2024-01-15T15:30:00', isScannedMultipleTimes: true, data: { productName: 'Hydraulic Parts', sku: 'HP-014', weight: '15kg', dimensions: '65x50x40cm', destination: 'Factory #3', priority: 'High', contents: ['Cylinders', 'Valves', 'Hoses'] }},
      ]},
    ],
  },
  {
    id: 'rack-6',
    name: 'C-02',
    x: 170,
    y: 240,
    width: 100,
    height: 40,
    shelves: [
      { id: 's16', level: 1, parcels: [
        { id: 'p15', qrCode: 'QR-015', scannedAt: '2024-01-15T16:00:00', isScannedMultipleTimes: false, data: { productName: 'Welding Supplies', sku: 'WS-015', weight: '9kg', dimensions: '45x35x30cm', destination: 'Factory #2', priority: 'Medium', contents: ['Electrodes', 'Wire', 'Masks'] }},
      ]},
      { id: 's17', level: 2, parcels: [
        { id: 'p16', qrCode: 'QR-016', scannedAt: '2024-01-15T16:15:00', isScannedMultipleTimes: false, data: { productName: 'Cutting Tools', sku: 'CT-016', weight: '4kg', dimensions: '35x25x20cm', destination: 'Store #41', priority: 'Low', contents: ['Blades', 'Handles', 'Guards'] }},
      ]},
      { id: 's18', level: 3, parcels: [] },
    ],
  },
];

const mockTopSellingItems = [
  { id: '1', name: 'Electronics Kit Pro', image: '', count: 1245, category: 'Electronics' },
  { id: '2', name: 'Industrial Tool Set', image: '', count: 987, category: 'Tools' },
  { id: '3', name: 'Safety Helmet X200', image: '', count: 856, category: 'Safety' },
  { id: '4', name: 'Motor Assembly Unit', image: '', count: 723, category: 'Machinery' },
  { id: '5', name: 'Sensor Bundle Pack', image: '', count: 654, category: 'Electronics' },
];

const mockTopStockedItems = [
  { id: '1', name: 'Packaging Materials', image: '', count: 5420, category: 'Supplies' },
  { id: '2', name: 'Cable Bundle Pack', image: '', count: 4850, category: 'Electronics' },
  { id: '3', name: 'Bolt & Nut Set', image: '', count: 4200, category: 'Hardware' },
  { id: '4', name: 'Safety Gloves', image: '', count: 3890, category: 'Safety' },
  { id: '5', name: 'Industrial Tape', image: '', count: 3450, category: 'Supplies' },
];

let mockRobotStatus = {
  battery: 78,
  isOnline: true,
  wifiConnected: true,
  wifiNetwork: 'WH-SECURE-5G',
  lastCalibration: '2024-01-14T08:00:00',
  maintenanceItems: [
    { id: '1', name: 'Wheel Alignment', status: 'ok', lastChecked: '2024-01-14', nextDue: '2024-02-14' },
    { id: '2', name: 'Camera Calibration', status: 'ok', lastChecked: '2024-01-13', nextDue: '2024-01-27' },
    { id: '3', name: 'Motor Inspection', status: 'warning', lastChecked: '2024-01-10', nextDue: '2024-01-17' },
    { id: '4', name: 'Sensor Cleaning', status: 'ok', lastChecked: '2024-01-15', nextDue: '2024-01-22' },
    { id: '5', name: 'Battery Health', status: 'ok', lastChecked: '2024-01-15', nextDue: '2024-02-15' },
    { id: '6', name: 'Software Update', status: 'critical', lastChecked: '2024-01-01', nextDue: '2024-01-15' },
  ],
};

const mockIncomingOrders = [
  { id: '1', expectedAt: '2024-01-15T18:00:00', items: 45, source: 'Supplier A', status: 'arriving' },
  { id: '2', expectedAt: '2024-01-15T20:00:00', items: 120, source: 'Factory Hub', status: 'in-transit' },
  { id: '3', expectedAt: '2024-01-16T09:00:00', items: 78, source: 'Supplier B', status: 'pending' },
  { id: '4', expectedAt: '2024-01-16T14:00:00', items: 200, source: 'Distribution Center', status: 'pending' },
];

const mockOutgoingOrders = [
  { id: '1', scheduledFor: '2024-01-15T17:00:00', items: 35, destination: 'Store #42', status: 'loading' },
  { id: '2', scheduledFor: '2024-01-15T19:00:00', items: 89, destination: 'Factory #1', status: 'pending' },
  { id: '3', scheduledFor: '2024-01-16T08:00:00', items: 156, destination: 'Store #15', status: 'pending' },
  { id: '4', scheduledFor: '2024-01-16T11:00:00', items: 42, destination: 'Lab #2', status: 'pending' },
];

const faqData = [
  {
    question: "How do I restart the warehouse robot?",
    answer: "Navigate to the Robot Control panel and click the 'Restart Robot' button. Wait for 30 seconds for the system to fully reboot. The status indicator will turn green when ready."
  },
  {
    question: "What should I do if the robot loses WiFi connection?",
    answer: "Go to Robot Settings > WiFi Configuration. Select your network from the available list and enter credentials. If issues persist, move the robot closer to the access point or contact IT support."
  },
  {
    question: "How do I calibrate the robot's movement?",
    answer: "Access the Robot Calibration panel. Use the directional controls (Forward, Backward, Left, Right) to test movement. If movement seems off, run the auto-calibration sequence by clicking 'Auto Calibrate'."
  },
  {
    question: "Why is a parcel showing a green mark?",
    answer: "A green mark indicates the QR code has been scanned multiple times. This is a duplicate scan alert - the parcel data won't be updated again. Check the notification log for details."
  },
  {
    question: "How do I add a new rack to the warehouse map?",
    answer: "Go to Warehouse Map > Edit Mode. Click 'Add Rack' and position it on the grid. Configure the rack name and number of shelves, then save your changes."
  },
  {
    question: "What do the maintenance status colors mean?",
    answer: "Green (OK): No action needed. Yellow (Warning): Maintenance due soon. Red (Critical): Immediate attention required. Check the maintenance tab for specific items."
  },
  {
    question: "How do I share sales data with the analytics team?",
    answer: "From the Dashboard, click the 'Share Data' button. Select the date range and data types to include. Enter the recipient email addresses and click 'Send Report'."
  },
  {
    question: "What happens when battery is critically low?",
    answer: "At 15% battery, the robot will automatically return to its charging station. Below 5%, it will enter safe mode and stop all operations. Always monitor battery levels during peak hours."
  },
];

const generateSalesData = (days) => {
  const data = [];
  const now = new Date();
  
  for (let i = days; i >= 0; i--) {
    const date = new Date(now);
    date.setDate(date.getDate() - i);
    data.push({
      date: date.toISOString().split('T')[0],
      sales: Math.floor(Math.random() * 50000) + 10000,
      orders: Math.floor(Math.random() * 200) + 50,
    });
  }
  
  return data;
};

// --- API Endpoints ---

app.get('/api/warehouses', (req, res) => {
  res.json(mockWarehouses);
});

app.get('/api/operators', (req, res) => {
  res.json(mockOperators);
});

app.get('/api/racks', (req, res) => {
  res.json(mockRacks);
});

app.get('/api/sales-data', (req, res) => {
  const days = parseInt(req.query.days) || 30;
  res.json(generateSalesData(days));
});

app.get('/api/top-items', (req, res) => {
    const type = req.query.type;
    if (type === 'stocked') {
        res.json(mockTopStockedItems);
    } else {
        res.json(mockTopSellingItems);
    }
});

app.get('/api/robot-status', (req, res) => {
  res.json(mockRobotStatus);
});

app.put('/api/robot-status', (req, res) => {
    const updatedStatus = req.body;
    mockRobotStatus = { ...mockRobotStatus, ...updatedStatus };
    res.json(mockRobotStatus);
});

app.get('/api/incoming-orders', (req, res) => {
  res.json(mockIncomingOrders);
});

app.get('/api/outgoing-orders', (req, res) => {
  res.json(mockOutgoingOrders);
});

app.get('/api/faqs', (req, res) => {
  res.json(faqData);
});

// Start server
app.listen(PORT, () => {
  console.log(`Backend server running on http://localhost:${PORT}`);
});
