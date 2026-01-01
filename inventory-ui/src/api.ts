import axios from 'axios';
import type { Item, InventoryMovement, CreateItemRequest, CreateMovementRequest } from './types';

const api = axios.create({
  baseURL: '/api',
  headers: {
    'Content-Type': 'application/json',
  },
});

export const itemsApi = {
  getAll: async (): Promise<Item[]> => {
    const response = await api.get<{ data: Item[] }>('/items');
    return response.data.data;
  },

  getById: async (id: string): Promise<Item> => {
    const response = await api.get<{ data: Item }>(`/items/${id}`);
    return response.data.data;
  },

  create: async (item: CreateItemRequest): Promise<Item> => {
    const response = await api.post<{ data: Item }>('/items', { item });
    return response.data.data;
  },

  getMovements: async (id: string): Promise<InventoryMovement[]> => {
    const response = await api.get<{ data: InventoryMovement[] }>(`/items/${id}/movements`);
    return response.data.data;
  },
};

export const movementsApi = {
  create: async (movement: CreateMovementRequest): Promise<InventoryMovement> => {
    const response = await api.post<{ data: InventoryMovement }>('/inventory_movements', {
      inventory_movement: movement,
    });
    return response.data.data;
  },
};

export default api;