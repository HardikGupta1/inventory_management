defmodule InventoryApiWeb.ItemController do
  use InventoryApiWeb, :controller

  alias InventoryApi.Inventory
  alias InventoryApi.Inventory.Item

  action_fallback InventoryApiWeb.FallbackController

  def index(conn, _params) do
    items = Inventory.list_items_with_stock()
    render(conn, :index, items: items)
  end

  def create(conn, %{"item" => item_params}) do
    with {:ok, %Item{} = item} <- Inventory.create_item(item_params) do
      item_with_stock = Map.put(item, :current_stock, Decimal.new(0))
      
      conn
      |> put_status(:created)
      |> put_resp_header("location", ~p"/api/items/#{item}")
      |> render(:show, item: item_with_stock)
    end
  end

  def show(conn, %{"id" => id}) do
    item = Inventory.get_item!(id)
    stock = Inventory.calculate_stock(id)
    item_with_stock = Map.put(item, :current_stock, stock)
    render(conn, :show, item: item_with_stock)
  end

  def update(conn, %{"id" => id, "item" => item_params}) do
    item = Inventory.get_item!(id)

    with {:ok, %Item{} = item} <- Inventory.update_item(item, item_params) do
      stock = Inventory.calculate_stock(id)
      item_with_stock = Map.put(item, :current_stock, stock)
      render(conn, :show, item: item_with_stock)
    end
  end

  def delete(conn, %{"id" => id}) do
    item = Inventory.get_item!(id)

    with {:ok, %Item{}} <- Inventory.delete_item(item) do
      send_resp(conn, :no_content, "")
    end
  end

  def movements(conn, %{"id" => id}) do
    movements = Inventory.list_movements_for_item(id)
    render(conn, :movements, movements: movements)
  end
end