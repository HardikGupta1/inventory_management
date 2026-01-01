defmodule InventoryApiWeb.Router do
  use InventoryApiWeb, :router

  pipeline :api do
    plug :accepts, ["json"]
  end

  scope "/api", InventoryApiWeb do
  pipe_through :api

  resources "/items", ItemController, except: [:new, :edit]
  get "/items/:id/movements", ItemController, :movements
  resources "/inventory_movements", InventoryMovementController, only: [:create, :index]
end

  # Enable LiveDashboard and Swoosh mailbox preview in development
  if Application.compile_env(:inventory_api, :dev_routes) do
    # If you want to use the LiveDashboard in production, you should put
    # it behind authentication and allow only admins to access it.
    # If your application does not have an admins-only section yet,
    # you can use Plug.BasicAuth to set up some basic authentication
    # as long as you are also using SSL (which you should anyway).
    import Phoenix.LiveDashboard.Router

    scope "/dev" do
      pipe_through [:fetch_session, :protect_from_forgery]

      live_dashboard "/dashboard", metrics: InventoryApiWeb.Telemetry
      forward "/mailbox", Plug.Swoosh.MailboxPreview
    end
  end
end
