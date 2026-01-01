defmodule InventoryApiWeb.InventoryMovementController do
  use InventoryApiWeb, :controller

  alias InventoryApi.Inventory
  alias InventoryApi.Inventory.InventoryMovement

  action_fallback InventoryApiWeb.FallbackController

  def index(conn, _params) do
    inventory_movements = Inventory.list_inventory_movements()
    render(conn, :index, inventory_movements: inventory_movements)
  end

  def create(conn, %{"inventory_movement" => inventory_movement_params}) do
    case Inventory.create_inventory_movement(inventory_movement_params) do
      {:ok, %InventoryMovement{} = inventory_movement} ->
        conn
        |> put_status(:created)
        |> render(:show, inventory_movement: inventory_movement)
      
      {:error, :negative_stock, message} ->
        conn
        |> put_status(:unprocessable_entity)
        |> json(%{errors: %{stock: [message]}})
      
      {:error, %Ecto.Changeset{} = changeset} ->
        conn
        |> put_status(:unprocessable_entity)
        |> put_view(json: InventoryApiWeb.ChangesetJSON)
        |> render(:error, changeset: changeset)
    end
  end
end