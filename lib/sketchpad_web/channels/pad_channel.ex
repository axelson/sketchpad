defmodule SketchpadWeb.PadChannel do
  use SketchpadWeb, :channel

  alias SketchpadWeb.Presence

  @inactive_time :timer.hours(1)

  def topic(pad_id), do: "pad:#{pad_id}"

  def broadcast_stroke_from(from, pad_id, user_id, stroke) do
    payload = %{
      user_id: user_id,
      stroke: stroke
    }

    SketchpadWeb.Endpoint.broadcast_from!(from, topic(pad_id), "stroke", payload)
  end

  def join("pad:" <> pad_id, _params, socket) do
    send(self(), :after_join)

    socket =
      socket
      |> assign(:pad_id, pad_id)
      |> assign(:timer_ref, schedule_shutdown(socket))

    {:ok, socket}
  end

  def handle_info(:after_join, socket) do
    push(socket, "presence_state", Presence.list(socket))
    {:ok, _ref} = Presence.track(socket, socket.assigns.user_id, %{})
    {:noreply, socket}
  end

  def handle_info(:inactive, socket) do
    {:stop, :normal, socket}
  end

  def handle_in(event, data, socket) do
    Process.cancel_timer(socket.assigns.timer_ref)
    socket = assign(socket, :timer_ref, schedule_shutdown(socket))
    do_handle_in(event, data, socket)
  end

  defp schedule_shutdown(socket) do
    ms = socket.assigns[:inactive_time] || @inactive_time
    Process.send_after(self(), :inactive, ms)
  end

  defp do_handle_in("stroke", data, socket) do
    %{user_id: user_id, pad_id: pad_id} = socket.assigns
    broadcast_stroke_from(self(), pad_id, user_id, data)

    {:reply, :ok, socket}
  end

  defp do_handle_in("clear", _, socket) do
    broadcast_clear(socket.assigns.pad_id)
    {:reply, :ok, socket}
  end

  defp do_handle_in("new_message", %{"body" => body}, socket) do
    broadcast!(socket, "new_message", %{
      user_id: socket.assigns.user_id,
      body: body
    })

    {:reply, :ok, socket}
  end

  def broadcast_clear(pad_id) do
    pad_id
    |> topic()
    |> SketchpadWeb.Endpoint.broadcast!("clear", %{})
  end
end
