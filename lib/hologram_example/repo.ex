defmodule HologramExample.Repo do
  use Ecto.Repo,
    otp_app: :hologram_example,
    adapter: Ecto.Adapters.Postgres
end
