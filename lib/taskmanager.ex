defmodule TaskManager.Task do
  @moduledoc "Simple Task struct"
  defstruct [:id, :title, :priority, :done, :inserted_at]
end

defmodule TaskManager do
  @moduledoc "In-memory helpers to manage a list of TaskManager.Task structs"
  alias TaskManager.Task

  # Generate a simple unique integer id
  def next_id, do: :erlang.unique_integer([:positive])

  # Create a new task struct
  def new_task(title, opts \\ []) when is_binary(title) do
    %Task{
      id: next_id(),
      title: title,
      priority: Keyword.get(opts, :priority, :normal),
      done: false,
      inserted_at: DateTime.utc_now()
    }
  end

  # add_task : append to list (keeps insertion order)
  def add_task(tasks, %Task{} = task) when is_list(tasks) do
    tasks ++ [task]
  end

  # remove_task : remove by id
  def remove_task(tasks, id) when is_list(tasks) do
    Enum.reject(tasks, fn %{id: tid} -> tid == id end)
  end

  # complete_task : mark a task as done using pattern matching with pin (^)
  def complete_task(tasks, id) when is_list(tasks) do
    Enum.map(tasks, fn
      %{id: ^id} = t -> %{t | done: true}
      t -> t
    end)
  end

  # update_task : merge attrs into the matching task
  def update_task(tasks, id, attrs) when is_list(tasks) and is_map(attrs) do
    Enum.map(tasks, fn
      %{id: ^id} = t -> Map.merge(t, attrs)
      t -> t
    end)
  end

  # filters & helpers
  def all(tasks), do: tasks
  def active(tasks), do: Enum.filter(tasks, fn t -> not t.done end)
  def completed(tasks), do: Enum.filter(tasks, fn t -> t.done end)
end
