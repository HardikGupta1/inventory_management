import  { useState } from 'react';
import ItemList from './components/ItemList';
import ItemForm from './components/ItemForm';
import MovementForm from './components/MovementForm';
import ItemDetail from './components/ItemDetail';
import type { Item } from './types';
import './App.css';

function App() {
  const [view, setView] = useState<'list' | 'create-item' | 'create-movement' | 'item-detail'>('list');
  const [selectedItem, setSelectedItem] = useState<Item | null>(null);
  const [refreshTrigger, setRefreshTrigger] = useState(0);

  const handleItemCreated = () => {
    setView('list');
    setRefreshTrigger(prev => prev + 1);
  };

  const handleMovementCreated = () => {
    setView('list');
    setRefreshTrigger(prev => prev + 1);
  };

  const handleViewDetail = (item: Item) => {
    setSelectedItem(item);
    setView('item-detail');
  };

  return (
    <div className="app">
      <header className="app-header">
        <h1>📦 Inventory Management System</h1>
      </header>

      <nav className="app-nav">
        <button 
          onClick={() => setView('list')}
          className={view === 'list' ? 'active' : ''}
        >
          📋 Items List
        </button>
        <button 
          onClick={() => setView('create-item')}
          className={view === 'create-item' ? 'active' : ''}
        >
          ➕ Create Item
        </button>
        <button 
          onClick={() => setView('create-movement')}
          className={view === 'create-movement' ? 'active' : ''}
        >
          📝 Record Movement
        </button>
      </nav>

      <main className="app-main">
        {view === 'list' && (
          <ItemList 
            refreshTrigger={refreshTrigger} 
            onViewDetail={handleViewDetail}
          />
        )}
        {view === 'create-item' && <ItemForm onSuccess={handleItemCreated} />}
        {view === 'create-movement' && <MovementForm onSuccess={handleMovementCreated} />}
        {view === 'item-detail' && selectedItem && (
          <ItemDetail item={selectedItem} onBack={() => setView('list')} />
        )}
      </main>
    </div>
  );
}

export default App;