defmodule InventoryApiWeb.InventoryMovementJSON do
  alias InventoryApi.Inventory.InventoryMovement

  @doc """
  Renders a list of inventory_movements.
  """
  def index(%{inventory_movements: inventory_movements}) do
    %{data: for(inventory_movement <- inventory_movements, do: data(inventory_movement))}
  end

  @doc """
  Renders a single inventory_movement.
  """
  def show(%{inventory_movement: inventory_movement}) do
    %{data: data(inventory_movement)}
  end

  defp data(%InventoryMovement{} = inventory_movement) do
    %{
      id: inventory_movement.id,
      item_id: inventory_movement.item_id,
      quantity: Decimal.to_float(inventory_movement.quantity),
      movement_type: inventory_movement.movement_type,
      created_at: inventory_movement.inserted_at
    }
  end
end