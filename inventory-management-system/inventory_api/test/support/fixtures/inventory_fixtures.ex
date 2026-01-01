defmodule InventoryApi.InventoryFixtures do
  @moduledoc """
  This module defines test helpers for creating
  entities via the `InventoryApi.Inventory` context.
  """

  @doc """
  Generate a unique item sku.
  """
  def unique_item_sku, do: "SKU#{System.unique_integer([:positive])}"

  @doc """
  Generate a item.
  """
  def item_fixture(attrs \\ %{}) do
    {:ok, item} =
      attrs
      |> Enum.into(%{
        name: "Test Item",
        sku: unique_item_sku(),
        unit: "pcs"
      })
      |> InventoryApi.Inventory.create_item()

    item
  end

  @doc """
  Generate a inventory_movement.
  """
  def inventory_movement_fixture(attrs \\ %{}) do
    item = 
      if Map.has_key?(attrs, :item_id) do
        nil
      else
        item_fixture()
      end

    {:ok, inventory_movement} =
      attrs
      |> Enum.into(%{
        item_id: attrs[:item_id] || item.id,
        movement_type: "IN",
        quantity: "10.0"
      })
      |> InventoryApi.Inventory.create_inventory_movement()

    inventory_movement
  end
end