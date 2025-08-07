defmodule HologramExampleWeb.Pages.MainPage do
  use Hologram.Page

  route("/")
  layout(HologramExampleWeb.Layouts.MainLayout)

  def init(_params, component, _server) do
    nodes = [
      %{id: 1, label: "Node A", x: 50, y: 100},
      %{id: 2, label: "Node B", x: 300, y: 220},
      %{id: 3, label: "Node C", x: 150, y: 350}
    ]

    lines = build_lines(nodes)

    component
    |> put_state(:nodes, nodes)
    |> put_state(:lines, lines)
    |> put_state(:dragging, false)
    |> put_state(:dragged_id, nil)
    |> put_state(:drag_offset, %{x: 0, y: 0})
  end

  defp build_lines(nodes) do
    node_count = Enum.count(nodes)

    nodes
    |> Enum.with_index()
    |> Enum.map(fn {node, idx} ->
      next_idx = if idx + 1 >= node_count, do: 0, else: idx + 1
      next_node = Enum.at(nodes, next_idx)

      %{
        x1: node.x + 60,
        y1: node.y + 30,
        x2: next_node.x + 60,
        y2: next_node.y + 30
      }
    end)
  end

  def template do
    ~HOLO"""
    <div
      class="relative"
      $pointer_move="pointer_move"
      $pointer_up="pointer_up"
    >
    <svg
      class="absolute top-0 left-0 z-0 w-screen h-screen pointer-events-none select-none"
    >
    {%for line <- @lines}
      <line
        x1={line.x1}
        y1={line.y1}
        x2={line.x2}
        y2={line.y2}
        class="stroke-2 stroke-neutral-300"
        stroke-dasharray="5"
      />
    {/for}
    </svg>

      {%for node <- @nodes}
      <div
        style={
          "left: #{node.x}px; top: #{node.y}px; cursor: #{@dragging && @dragged_id == node.id && "grabbing" || "grab"}; transform: scale(#{@dragging && @dragged_id == node.id && "1.1" || "1.0"});"
        }
        class="absolute flex items-center justify-center px-8 py-6 font-mono transition-transform duration-200 bg-purple-100 border-2 border-purple-700 shadow-md rounded-xl"
        $pointer_down={:drag_start, id: node.id}
      >
        <span
          class="pointer-events-none select-none"
        >{node.label}</span>
      </div>
      {/for}
    </div>
    """
  end

  def action(:drag_start, params, component) do
    node_id = params[:id] || params["id"]
    event = params[:event] || params["event"]
    int_id = as_int(node_id)
    node = Enum.find(component.state.nodes, &(&1.id == int_id))
    offset_x = event[:client_x] - node.x
    offset_y = event[:client_y] - node.y

    component
    |> put_state(:dragging, true)
    |> put_state(:dragged_id, int_id)
    |> put_state(:drag_offset, %{x: offset_x, y: offset_y})
  end

  def action(:pointer_move, %{event: event}, component) do
    if component.state.dragging do
      int_id = component.state.dragged_id
      offset = component.state.drag_offset
      new_x = event[:client_x] - offset.x
      new_y = event[:client_y] - offset.y

      IO.inspect({:pointer_move, int_id, new_x, new_y, event[:client_x], event[:client_y]})

      new_nodes =
        Enum.map(component.state.nodes, fn n ->
          if n.id == int_id, do: %{n | x: new_x, y: new_y}, else: n
        end)

      new_lines = build_lines(new_nodes)

      component
      |> put_state(:nodes, new_nodes)
      |> put_state(:lines, new_lines)
    else
      component
    end
  end

  def action(:pointer_up, _params, component) do
    component
    |> put_state(:dragging, false)
    |> put_state(:dragged_id, nil)
    |> put_state(:drag_offset, %{x: 0, y: 0})
  end

  defp as_int(id) when is_integer(id), do: id
  defp as_int(id) when is_binary(id), do: String.to_integer(id)
end
