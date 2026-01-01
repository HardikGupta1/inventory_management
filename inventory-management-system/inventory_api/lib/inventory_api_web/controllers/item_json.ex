defmodule InventoryApiWeb.ItemJSON do
  alias InventoryApi.Inventory.Item

  @doc """
  Renders a list of items.
  """
  def index(%{items: items}) do
    %{data: for(item <- items, do: data(item))}
  end

  @doc """
  Renders a single item.
  """
  def show(%{item: item}) do
    %{data: data(item)}
  end

  def movements(%{movements: movements}) do
    %{data: for(movement <- movements, do: movement_data(movement))}
  end

  defp data(%Item{} = item) do
    %{
      id: item.id,
      name: item.name,
      sku: item.sku,
      unit: item.unit,
      current_stock: if(Map.has_key?(item, :current_stock), do: Decimal.to_float(item.current_stock), else: 0)
    }
  end

  defp movement_data(movement) do
    %{
      id: movement.id,
      quantity: Decimal.to_float(movement.quantity),
      movement_type: movement.movement_type,
      created_at: movement.inserted_at
    }
  end
end