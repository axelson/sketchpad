defmodule SketchpadWeb.Presence do
  @moduledoc """
  Tracks which users are present on each pad.
  """
  use Phoenix.Presence,
    otp_app: :sketchpad,
    pubsub_server: Sketchpad.PubSub
end
