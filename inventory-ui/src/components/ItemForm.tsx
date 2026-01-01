import React, { useState } from 'react';
import { itemsApi } from '../api';
import type { CreateItemRequest } from '../types';

interface ItemFormProps {
  onSuccess: () => void;
}

const ItemForm: React.FC<ItemFormProps> = ({ onSuccess }) => {
  const [formData, setFormData] = useState<CreateItemRequest>({
    name: '',
    sku: '',
    unit: 'pcs',
  });
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState<string | null>(null);

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setLoading(true);
    setError(null);

    try {
      await itemsApi.create(formData);
      setFormData({ name: '', sku: '', unit: 'pcs' });
      onSuccess();
    } catch (err: any) {
      const errorMsg = err.response?.data?.errors 
        ? Object.values(err.response.data.errors).flat().join(', ')
        : 'Failed to create item';
      setError(errorMsg);
      console.error(err);
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="form-container">
      <h2>Create New Item</h2>
      
      <form onSubmit={handleSubmit}>
        <div className="form-group">
          <label htmlFor="name">Name *</label>
          <input
            id="name"
            type="text"
            value={formData.name}
            onChange={(e) => setFormData({ ...formData, name: e.target.value })}
            required
          />
        </div>

        <div className="form-group">
          <label htmlFor="sku">SKU *</label>
          <input
            id="sku"
            type="text"
            value={formData.sku}
            onChange={(e) => setFormData({ ...formData, sku: e.target.value })}
            required
          />
          <small>Must be unique</small>
        </div>

        <div className="form-group">
          <label htmlFor="unit">Unit *</label>
          <select
            id="unit"
            value={formData.unit}
            onChange={(e) => setFormData({ ...formData, unit: e.target.value as any })}
            required
          >
            <option value="pcs">Pieces (pcs)</option>
            <option value="kg">Kilograms (kg)</option>
            <option value="litre">Litres (litre)</option>
          </select>
        </div>

        {error && <div className="error">{error}</div>}

        <button type="submit" disabled={loading}>
          {loading ? 'Creating...' : 'Create Item'}
        </button>
      </form>
    </div>
  );
};

export default ItemForm;