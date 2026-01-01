defmodule InventoryApiWeb.Endpoint do
  use Phoenix.Endpoint, otp_app: :inventory_api

  @session_options [
    store: :cookie,
    key: "_inventory_api_key",
    signing_salt: "bVkpt5dp",
    same_site: "Lax"
  ]

  socket "/live", Phoenix.LiveView.Socket,
    websocket: [connect_info: [session: @session_options]],
    longpoll: [connect_info: [session: @session_options]]

  plug Plug.Static,
    at: "/",
    from: :inventory_api,
    gzip: not code_reloading?,
    only: InventoryApiWeb.static_paths(),
    raise_on_missing_only: code_reloading?

  if code_reloading? do
    plug Phoenix.CodeReloader
    plug Phoenix.Ecto.CheckRepoStatus, otp_app: :inventory_api
  end

  plug Phoenix.LiveDashboard.RequestLogger,
    param_key: "request_logger",
    cookie_key: "request_logger"

  plug Plug.RequestId
  plug Plug.Telemetry, event_prefix: [:phoenix, :endpoint]

  plug Plug.Parsers,
    parsers: [:urlencoded, :multipart, :json],
    pass: ["*/*"],
    json_decoder: Phoenix.json_library()

  plug Plug.MethodOverride
  plug Plug.Head
  plug Plug.Session, @session_options

  # ===== ADD CORSICA PLUG HERE =====
  plug Corsica,
    origins: ["http://localhost:5173", "http://localhost:3000"],
    allow_headers: ["content-type"],
    allow_methods: ["GET", "POST", "PUT", "DELETE"]
  # ================================

  plug InventoryApiWeb.Router
end