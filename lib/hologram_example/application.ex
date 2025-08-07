defmodule HologramExample.Application do
  # See https://hexdocs.pm/elixir/Application.html
  # for more information on OTP Applications
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      HologramExampleWeb.Telemetry,
      HologramExample.Repo,
      {DNSCluster, query: Application.get_env(:hologram_example, :dns_cluster_query) || :ignore},
      {Phoenix.PubSub, name: HologramExample.PubSub},
      # Start the Finch HTTP client for sending emails
      {Finch, name: HologramExample.Finch},
      # Start a worker by calling: HologramExample.Worker.start_link(arg)
      # {HologramExample.Worker, arg},
      # Start to serve requests, typically the last entry
      HologramExampleWeb.Endpoint
    ]

    # See https://hexdocs.pm/elixir/Supervisor.html
    # for other strategies and supported options
    opts = [strategy: :one_for_one, name: HologramExample.Supervisor]
    Supervisor.start_link(children, opts)
  end

  # Tell Phoenix to update the endpoint configuration
  # whenever the application is updated.
  @impl true
  def config_change(changed, _new, removed) do
    HologramExampleWeb.Endpoint.config_change(changed, removed)
    :ok
  end
end
