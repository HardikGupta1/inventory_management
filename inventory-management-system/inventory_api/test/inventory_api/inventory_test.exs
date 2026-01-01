defmodule InventoryApi.InventoryTest do
  use InventoryApi.DataCase

  alias InventoryApi.Inventory

  describe "items" do
    alias InventoryApi.Inventory.Item

    import InventoryApi.InventoryFixtures

    @invalid_attrs %{name: nil, sku: nil, unit: nil}

    test "list_items/0 returns all items" do
      item = item_fixture()
      assert Inventory.list_items() == [item]
    end

    test "get_item!/1 returns the item with given id" do
      item = item_fixture()
      assert Inventory.get_item!(item.id) == item
    end

    test "create_item/1 with valid data creates a item" do
      valid_attrs = %{name: "Test Item", sku: "TEST001", unit: "pcs"}

      assert {:ok, %Item{} = item} = Inventory.create_item(valid_attrs)
      assert item.name == "Test Item"
      assert item.sku == "TEST001"
      assert item.unit == "pcs"
    end

    test "create_item/1 with invalid data returns error changeset" do
      assert {:error, %Ecto.Changeset{}} = Inventory.create_item(@invalid_attrs)
    end

    test "create_item/1 with invalid unit returns error" do
      invalid_attrs = %{name: "Test", sku: "TEST001", unit: "invalid"}
      assert {:error, %Ecto.Changeset{}} = Inventory.create_item(invalid_attrs)
    end
  end

  describe "inventory_movements" do
    alias InventoryApi.Inventory.InventoryMovement

    import InventoryApi.InventoryFixtures

    test "list_inventory_movements/0 returns all inventory_movements" do
      item = item_fixture()
      movement = inventory_movement_fixture(item_id: item.id)
      movements = Inventory.list_inventory_movements()
      assert length(movements) == 1
      assert hd(movements).id == movement.id
    end

    test "create_inventory_movement/1 with valid data creates a movement" do
      item = item_fixture()
      valid_attrs = %{
        item_id: item.id,
        quantity: "10.5",
        movement_type: "IN"
      }

      assert {:ok, %InventoryMovement{} = movement} = Inventory.create_inventory_movement(valid_attrs)
      assert Decimal.equal?(movement.quantity, Decimal.new("10.5"))
      assert movement.movement_type == "IN"
    end

    test "create_inventory_movement/1 with invalid movement_type returns error" do
      item = item_fixture()
      invalid_attrs = %{
        item_id: item.id,
        quantity: "10",
        movement_type: "INVALID"
      }

      assert {:error, %Ecto.Changeset{}} = Inventory.create_inventory_movement(invalid_attrs)
    end
  end

  describe "stock calculation" do
    import InventoryApi.InventoryFixtures

    test "calculate_stock/1 returns 0 for item with no movements" do
      item = item_fixture()
      assert Decimal.equal?(Inventory.calculate_stock(item.id), Decimal.new(0))
    end

    test "calculate_stock/1 correctly calculates stock with IN movements" do
      item = item_fixture()
      inventory_movement_fixture(item_id: item.id, quantity: "10", movement_type: "IN")
      inventory_movement_fixture(item_id: item.id, quantity: "5", movement_type: "IN")
      
      stock = Inventory.calculate_stock(item.id)
      assert Decimal.equal?(stock, Decimal.new(15))
    end

    test "calculate_stock/1 correctly calculates stock with IN and OUT movements" do
      item = item_fixture()
      inventory_movement_fixture(item_id: item.id, quantity: "20", movement_type: "IN")
      inventory_movement_fixture(item_id: item.id, quantity: "7", movement_type: "OUT")
      
      stock = Inventory.calculate_stock(item.id)
      assert Decimal.equal?(stock, Decimal.new(13))
    end

    test "calculate_stock/1 correctly handles ADJUSTMENT movements" do
      item = item_fixture()
      inventory_movement_fixture(item_id: item.id, quantity: "10", movement_type: "IN")
      inventory_movement_fixture(item_id: item.id, quantity: "3", movement_type: "ADJUSTMENT")
      
      stock = Inventory.calculate_stock(item.id)
      assert Decimal.equal?(stock, Decimal.new(13))
    end

    test "calculate_stock/1 with complex movements" do
      item = item_fixture()
      inventory_movement_fixture(item_id: item.id, quantity: "100", movement_type: "IN")
      inventory_movement_fixture(item_id: item.id, quantity: "30", movement_type: "OUT")
      inventory_movement_fixture(item_id: item.id, quantity: "20", movement_type: "IN")
      inventory_movement_fixture(item_id: item.id, quantity: "15", movement_type: "OUT")
      inventory_movement_fixture(item_id: item.id, quantity: "5", movement_type: "ADJUSTMENT")
      
      # 100 - 30 + 20 - 15 + 5 = 80
      stock = Inventory.calculate_stock(item.id)
      assert Decimal.equal?(stock, Decimal.new(80))
    end
  end

  describe "negative stock prevention" do
    import InventoryApi.InventoryFixtures

    test "create_inventory_movement/1 rejects OUT movement that would make stock negative" do
      item = item_fixture()
      inventory_movement_fixture(item_id: item.id, quantity: "10", movement_type: "IN")
      
      # Try to take out more than available
      invalid_attrs = %{
        item_id: item.id,
        quantity: "15",
        movement_type: "OUT"
      }

      assert {:error, :negative_stock, message} = Inventory.create_inventory_movement(invalid_attrs)
      assert message =~ "Stock cannot be negative"
      
      # Verify stock is still 10
      stock = Inventory.calculate_stock(item.id)
      assert Decimal.equal?(stock, Decimal.new(10))
    end

    test "create_inventory_movement/1 rejects OUT movement from empty stock" do
      item = item_fixture()
      
      invalid_attrs = %{
        item_id: item.id,
        quantity: "5",
        movement_type: "OUT"
      }

      assert {:error, :negative_stock, _message} = Inventory.create_inventory_movement(invalid_attrs)
      
      # Verify stock is still 0
      stock = Inventory.calculate_stock(item.id)
      assert Decimal.equal?(stock, Decimal.new(0))
    end

    test "create_inventory_movement/1 allows OUT movement that keeps stock at zero" do
      item = item_fixture()
      inventory_movement_fixture(item_id: item.id, quantity: "10", movement_type: "IN")
      
      valid_attrs = %{
        item_id: item.id,
        quantity: "10",
        movement_type: "OUT"
      }

      assert {:ok, _movement} = Inventory.create_inventory_movement(valid_attrs)
      
      stock = Inventory.calculate_stock(item.id)
      assert Decimal.equal?(stock, Decimal.new(0))
    end

    test "create_inventory_movement/1 rejects negative ADJUSTMENT that would make stock negative" do
      item = item_fixture()
      inventory_movement_fixture(item_id: item.id, quantity: "10", movement_type: "IN")
      
      # Negative adjustment represented as negative quantity
      # But our schema validates quantity > 0, so this would fail validation
      # In a real system, you might want ADJUSTMENT to accept negative values
      # For this test, we'll show the current behavior
      
      invalid_attrs = %{
        item_id: item.id,
        quantity: "-15",
        movement_type: "ADJUSTMENT"
      }

      assert {:error, %Ecto.Changeset{}} = Inventory.create_inventory_movement(invalid_attrs)
    end
  end
end