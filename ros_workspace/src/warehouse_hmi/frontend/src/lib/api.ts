
const API_BASE_URL = 'http://localhost:3001/api';

export const fetchWarehouses = async () => {
  const response = await fetch(`${API_BASE_URL}/warehouses`);
  if (!response.ok) throw new Error('Failed to fetch warehouses');
  return response.json();
};

export const fetchOperators = async () => {
  const response = await fetch(`${API_BASE_URL}/operators`);
  if (!response.ok) throw new Error('Failed to fetch operators');
  return response.json();
};

export const fetchRacks = async () => {
  const response = await fetch(`${API_BASE_URL}/racks`);
  if (!response.ok) throw new Error('Failed to fetch racks');
  return response.json();
};

export const fetchSalesData = async (days = 30) => {
  const response = await fetch(`${API_BASE_URL}/sales-data?days=${days}`);
  if (!response.ok) throw new Error('Failed to fetch sales data');
  return response.json();
};

export const fetchTopItems = async (type: 'selling' | 'stocked') => {
  const response = await fetch(`${API_BASE_URL}/top-items?type=${type}`);
  if (!response.ok) throw new Error('Failed to fetch top items');
  return response.json();
};

export const fetchRobotStatus = async () => {
  const response = await fetch(`${API_BASE_URL}/robot-status`);
  if (!response.ok) throw new Error('Failed to fetch robot status');
  return response.json();
};

export const updateRobotStatus = async (status: any) => {
  const response = await fetch(`${API_BASE_URL}/robot-status`, {
    method: 'PUT',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(status),
  });
  if (!response.ok) throw new Error('Failed to update robot status');
  return response.json();
};

export const fetchIncomingOrders = async () => {
  const response = await fetch(`${API_BASE_URL}/incoming-orders`);
  if (!response.ok) throw new Error('Failed to fetch incoming orders');
  return response.json();
};

export const fetchOutgoingOrders = async () => {
  const response = await fetch(`${API_BASE_URL}/outgoing-orders`);
  if (!response.ok) throw new Error('Failed to fetch outgoing orders');
  return response.json();
};

export const fetchFaqs = async () => {
  const response = await fetch(`${API_BASE_URL}/faqs`);
  if (!response.ok) throw new Error('Failed to fetch faqs');
  return response.json();
};
