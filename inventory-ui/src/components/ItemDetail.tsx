import React, { useEffect, useState } from 'react';
import { itemsApi } from '../api';
import type { Item, InventoryMovement } from '../types';

interface ItemDetailProps {
  item: Item;
  onBack: () => void;
}

const ItemDetail: React.FC<ItemDetailProps> = ({ item, onBack }) => {
  const [movements, setMovements] = useState<InventoryMovement[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  useEffect(() => {
    const fetchMovements = async () => {
      try {
        setLoading(true);
        const data = await itemsApi.getMovements(item.id);
        setMovements(data);
        setError(null);
      } catch (err) {
        setError('Failed to fetch movement history');
        console.error(err);
      } finally {
        setLoading(false);
      }
    };

    fetchMovements();
  }, [item.id]);

  const formatDate = (dateString: string) => {
    return new Date(dateString).toLocaleString();
  };

  return (
    <div className="item-detail">
      <button onClick={onBack} className="back-button">← Back to List</button>
      
      <div className="item-header">
        <h2>{item.name}</h2>
        <div className="item-info">
          <div className="info-item">
            <span className="label">SKU:</span>
            <span className="value">{item.sku}</span>
          </div>
          <div className="info-item">
            <span className="label">Unit:</span>
            <span className="value">{item.unit}</span>
          </div>
          <div className="info-item">
            <span className="label">Current Stock:</span>
            <span className="value stock-highlight">{item.current_stock.toFixed(2)}</span>
          </div>
        </div>
      </div>

      <div className="movement-history">
        <h3>Movement History</h3>
        
        {loading ? (
          <div className="loading">Loading movements...</div>
        ) : error ? (
          <div className="error">{error}</div>
        ) : movements.length === 0 ? (
          <p className="empty-state">No movements recorded for this item yet.</p>
        ) : (
          <table>
            <thead>
              <tr>
                <th>Date</th>
                <th>Type</th>
                <th>Quantity</th>
              </tr>
            </thead>
            <tbody>
              {movements.map((movement) => (
                <tr key={movement.id}>
                  <td>{formatDate(movement.created_at)}</td>
                  <td>
                    <span className={`movement-type movement-${movement.movement_type.toLowerCase()}`}>
                      {movement.movement_type}
                    </span>
                  </td>
                  <td>{movement.quantity.toFixed(2)}</td>
                </tr>
              ))}
            </tbody>
          </table>
        )}
      </div>

      <div className="calculation-note">
        <h4>Stock Calculation:</h4>
        <p>Current Stock = sum(IN) - sum(OUT) + sum(ADJUSTMENT)</p>
      </div>
    </div>
  );
};

export default ItemDetail;