defmodule InventoryApiWeb.InventoryMovementControllerTest do
  use InventoryApiWeb.ConnCase

  import InventoryApi.InventoryFixtures
  alias InventoryApi.Inventory.InventoryMovement

  @create_attrs %{
    quantity: "120.5",
    movement_type: "some movement_type"
  }
  @update_attrs %{
    quantity: "456.7",
    movement_type: "some updated movement_type"
  }
  @invalid_attrs %{quantity: nil, movement_type: nil}

  setup %{conn: conn} do
    {:ok, conn: put_req_header(conn, "accept", "application/json")}
  end

  describe "index" do
    test "lists all inventory_movements", %{conn: conn} do
      conn = get(conn, ~p"/api/inventory_movements")
      assert json_response(conn, 200)["data"] == []
    end
  end

  describe "create inventory_movement" do
    test "renders inventory_movement when data is valid", %{conn: conn} do
      conn = post(conn, ~p"/api/inventory_movements", inventory_movement: @create_attrs)
      assert %{"id" => id} = json_response(conn, 201)["data"]

      conn = get(conn, ~p"/api/inventory_movements/#{id}")

      assert %{
               "id" => ^id,
               "movement_type" => "some movement_type",
               "quantity" => "120.5"
             } = json_response(conn, 200)["data"]
    end

    test "renders errors when data is invalid", %{conn: conn} do
      conn = post(conn, ~p"/api/inventory_movements", inventory_movement: @invalid_attrs)
      assert json_response(conn, 422)["errors"] != %{}
    end
  end

  describe "update inventory_movement" do
    setup [:create_inventory_movement]

    test "renders inventory_movement when data is valid", %{conn: conn, inventory_movement: %InventoryMovement{id: id} = inventory_movement} do
      conn = put(conn, ~p"/api/inventory_movements/#{inventory_movement}", inventory_movement: @update_attrs)
      assert %{"id" => ^id} = json_response(conn, 200)["data"]

      conn = get(conn, ~p"/api/inventory_movements/#{id}")

      assert %{
               "id" => ^id,
               "movement_type" => "some updated movement_type",
               "quantity" => "456.7"
             } = json_response(conn, 200)["data"]
    end

    test "renders errors when data is invalid", %{conn: conn, inventory_movement: inventory_movement} do
      conn = put(conn, ~p"/api/inventory_movements/#{inventory_movement}", inventory_movement: @invalid_attrs)
      assert json_response(conn, 422)["errors"] != %{}
    end
  end

  describe "delete inventory_movement" do
    setup [:create_inventory_movement]

    test "deletes chosen inventory_movement", %{conn: conn, inventory_movement: inventory_movement} do
      conn = delete(conn, ~p"/api/inventory_movements/#{inventory_movement}")
      assert response(conn, 204)

      assert_error_sent 404, fn ->
        get(conn, ~p"/api/inventory_movements/#{inventory_movement}")
      end
    end
  end

  defp create_inventory_movement(_) do
    inventory_movement = inventory_movement_fixture()

    %{inventory_movement: inventory_movement}
  end
end
