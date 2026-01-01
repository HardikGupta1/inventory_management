import React, { useEffect, useState } from 'react';
import { itemsApi } from '../api';
import type { Item } from '../types';

interface ItemListProps {
  refreshTrigger: number;
  onViewDetail: (item: Item) => void;
}

const ItemList: React.FC<ItemListProps> = ({ refreshTrigger, onViewDetail }) => {
  const [items, setItems] = useState<Item[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  useEffect(() => {
    const fetchItems = async () => {
      try {
        setLoading(true);
        const data = await itemsApi.getAll();
        setItems(data);
        setError(null);
      } catch (err) {
        setError('Failed to fetch items');
        console.error(err);
      } finally {
        setLoading(false);
      }
    };

    fetchItems();
  }, [refreshTrigger]);

  if (loading) return <div className="loading">Loading items...</div>;
  if (error) return <div className="error">{error}</div>;

  return (
    <div className="item-list">
      <h2>Inventory Items</h2>
      
      {items.length === 0 ? (
        <p className="empty-state">No items found. Create your first item to get started.</p>
      ) : (
        <table>
          <thead>
            <tr>
              <th>Name</th>
              <th>SKU</th>
              <th>Unit</th>
              <th>Current Stock</th>
              <th>Actions</th>
            </tr>
          </thead>
          <tbody>
            {items.map((item) => (
              <tr key={item.id}>
                <td>{item.name}</td>
                <td>{item.sku}</td>
                <td>{item.unit}</td>
                <td className={item.current_stock === 0 ? 'stock-zero' : 'stock-positive'}>
                  {item.current_stock.toFixed(2)}
                </td>
                <td>
                  <button onClick={() => onViewDetail(item)} className="btn-small">
                    View Details
                  </button>
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      )}
    </div>
  );
};

export default ItemList;