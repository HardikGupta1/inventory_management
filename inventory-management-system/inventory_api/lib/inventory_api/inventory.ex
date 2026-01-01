defmodule InventoryApi.Inventory do
  @moduledoc """
  The Inventory context.
  """

  import Ecto.Query, warn: false
  alias InventoryApi.Repo

  alias InventoryApi.Inventory.Item
  alias InventoryApi.Inventory.InventoryMovement

  # Items

  def list_items do
    Repo.all(Item)
  end

  def list_items_with_stock do
    items = Repo.all(Item)
    
    Enum.map(items, fn item ->
      stock = calculate_stock(item.id)
      Map.put(item, :current_stock, stock)
    end)
  end

  def get_item!(id), do: Repo.get!(Item, id)

  def create_item(attrs \\ %{}) do
    %Item{}
    |> Item.changeset(attrs)
    |> Repo.insert()
  end

  def update_item(%Item{} = item, attrs) do
    item
    |> Item.changeset(attrs)
    |> Repo.update()
  end

  def delete_item(%Item{} = item) do
    Repo.delete(item)
  end

  def change_item(%Item{} = item, attrs \\ %{}) do
    Item.changeset(item, attrs)
  end

  # Inventory Movements

  def list_inventory_movements do
    Repo.all(InventoryMovement) |> Repo.preload(:item)
  end

  def list_movements_for_item(item_id) do
    InventoryMovement
    |> where([m], m.item_id == ^item_id)
    |> order_by([m], desc: m.inserted_at)
    |> Repo.all()
  end

  def get_inventory_movement!(id), do: Repo.get!(InventoryMovement, id)

  def create_inventory_movement(attrs \\ %{}) do
    changeset = InventoryMovement.changeset(%InventoryMovement{}, attrs)
    
    with {:ok, movement} <- Repo.insert(changeset) do
      # Check if stock would go negative after this movement
      item_id = movement.item_id
      new_stock = calculate_stock(item_id)
      
      if Decimal.lt?(new_stock, Decimal.new(0)) do
        # Rollback the transaction
        Repo.delete(movement)
        {:error, :negative_stock, "Stock cannot be negative. Current stock would be: #{new_stock}"}
      else
        {:ok, Repo.preload(movement, :item)}
      end
    end
  end

  def delete_inventory_movement(%InventoryMovement{} = inventory_movement) do
    Repo.delete(inventory_movement)
  end

  def change_inventory_movement(%InventoryMovement{} = inventory_movement, attrs \\ %{}) do
    InventoryMovement.changeset(inventory_movement, attrs)
  end

  # Stock Calculation

  @doc """
  Calculate current stock for an item based on all movements.
  Stock = sum(IN) - sum(OUT) + sum(ADJUSTMENT)
  """
  def calculate_stock(item_id) do
    movements = list_movements_for_item(item_id)
    
    Enum.reduce(movements, Decimal.new(0), fn movement, acc ->
      case movement.movement_type do
        "IN" -> Decimal.add(acc, movement.quantity)
        "OUT" -> Decimal.sub(acc, movement.quantity)
        "ADJUSTMENT" -> Decimal.add(acc, movement.quantity)
      end
    end)
  end
end