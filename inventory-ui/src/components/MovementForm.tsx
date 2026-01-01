import React, { useState, useEffect } from 'react';
import { itemsApi, movementsApi } from '../api';
import type { Item, CreateMovementRequest } from '../types';

interface MovementFormProps {
  onSuccess: () => void;
}

const MovementForm: React.FC<MovementFormProps> = ({ onSuccess }) => {
  const [items, setItems] = useState<Item[]>([]);
  const [formData, setFormData] = useState<CreateMovementRequest>({
    item_id: '',
    quantity: 0,
    movement_type: 'IN',
  });
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState<string | null>(null);

  useEffect(() => {
    const fetchItems = async () => {
      try {
        const data = await itemsApi.getAll();
        setItems(data);
      } catch (err) {
        console.error('Failed to fetch items:', err);
      }
    };

    fetchItems();
  }, []);

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setLoading(true);
    setError(null);

    try {
      await movementsApi.create(formData);
      setFormData({ item_id: '', quantity: 0, movement_type: 'IN' });
      onSuccess();
    } catch (err: any) {
      const errorMsg = err.response?.data?.errors 
        ? Object.values(err.response.data.errors).flat().join(', ')
        : 'Failed to record movement';
      setError(errorMsg);
      console.error(err);
    } finally {
      setLoading(false);
    }
  };

  const selectedItem = items.find(item => item.id === formData.item_id);

  return (
    <div className="form-container">
      <h2>Record Inventory Movement</h2>
      
      {items.length === 0 ? (
        <p className="empty-state">No items available. Please create an item first.</p>
      ) : (
        <form onSubmit={handleSubmit}>
          <div className="form-group">
            <label htmlFor="item_id">Item *</label>
            <select
              id="item_id"
              value={formData.item_id}
              onChange={(e) => setFormData({ ...formData, item_id: e.target.value })}
              required
            >
              <option value="">Select an item...</option>
              {items.map((item) => (
                <option key={item.id} value={item.id}>
                  {item.name} ({item.sku}) - Stock: {item.current_stock.toFixed(2)} {item.unit}
                </option>
              ))}
            </select>
          </div>

          {selectedItem && (
            <div className="info-box">
              <strong>Current Stock:</strong> {selectedItem.current_stock.toFixed(2)} {selectedItem.unit}
            </div>
          )}

          <div className="form-group">
            <label htmlFor="movement_type">Movement Type *</label>
            <select
              id="movement_type"
              value={formData.movement_type}
              onChange={(e) => setFormData({ ...formData, movement_type: e.target.value as any })}
              required
            >
              <option value="IN">IN (Add stock)</option>
              <option value="OUT">OUT (Remove stock)</option>
              <option value="ADJUSTMENT">ADJUSTMENT (Correct stock)</option>
            </select>
          </div>

          <div className="form-group">
            <label htmlFor="quantity">Quantity *</label>
            <input
              id="quantity"
              type="number"
              step="0.01"
              min="0.01"
              value={formData.quantity || ''}
              onChange={(e) => setFormData({ ...formData, quantity: parseFloat(e.target.value) || 0 })}
              required
            />
            <small>Must be greater than 0</small>
          </div>

          {error && <div className="error">{error}</div>}

          <button type="submit" disabled={loading}>
            {loading ? 'Recording...' : 'Record Movement'}
          </button>
        </form>
      )}
    </div>
  );
};

export default MovementForm;