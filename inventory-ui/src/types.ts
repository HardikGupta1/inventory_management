export interface Item {
  id: string;
  name: string;
  sku: string;
  unit: 'pcs' | 'kg' | 'litre';
  current_stock: number;
}

export interface InventoryMovement {
  id: string;
  item_id: string;
  quantity: number;
  movement_type: 'IN' | 'OUT' | 'ADJUSTMENT';
  created_at: string;
}

export interface CreateItemRequest {
  name: string;
  sku: string;
  unit: 'pcs' | 'kg' | 'litre';
}

export interface CreateMovementRequest {
  item_id: string;
  quantity: number;
  movement_type: 'IN' | 'OUT' | 'ADJUSTMENT';
}