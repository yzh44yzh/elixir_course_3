defmodule BeTeam.Requests do
  @moduledoc """
  The Requests context.
  """

  import Ecto.Query, only: [where: 3]
  alias BeTeam.Repo
  alias BeTeam.Requests.Request
  alias Ecto.Changeset

  def list_requests_by_sender(sender_id) do
    list_requests_by_sender(sender_id, [])
  end

  def list_requests_by_sender(sender_id, preload) do
    Request
    |> where([r], r.sender_id == ^sender_id)
    |> where([r], r.status != "finished")
    |> Repo.all()
    |> Repo.preload(preload)
  end

  def list_requests_by_receiver(receiver_id) do
    list_requests_by_receiver(receiver_id, [])
  end

  def list_requests_by_receiver(receiver_id, preload) do
    Request
    |> where([r], r.receiver_id == ^receiver_id)
    |> where([r], r.status != "finished")
    |> Repo.all()
    |> Repo.preload(preload)
  end

  def archive(employee_id, preload) do
    Request
    |> where([r], r.sender_id == ^employee_id)
    |> where([r], r.status == "finished")
    |> Repo.all()
    |> Repo.preload(preload)
  end

  def list_requests(), do: list_requests([])

  def list_requests([]), do: Repo.all(Request)

  def list_requests(list), do: Repo.all(Request) |> Repo.preload(list)

  @doc """
  Gets a single request.

  Raises `Ecto.NoResultsError` if the Request does not exist.

  ## Examples

      iex> get_request!(123)
      %Request{}

      iex> get_request!(456)
      ** (Ecto.NoResultsError)

  """
  def get_request!(id), do: get_request!(id, [])

  def get_request!(id, []), do: Repo.get!(Request, id)

  def get_request!(id, list), do: Repo.get!(Request, id) |> Repo.preload(list)

  def get_request(id), do: Repo.get(Request, id)

  @doc """
  Creates a request.

  ## Examples

      iex> create_request(%{field: value})
      {:ok, %Request{}}

      iex> create_request(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_request(%{"request" => attrs}, sender_id) do
    attrs =
      attrs
      |> Map.put("sender_id", sender_id)
      |> Map.put("status", "initial")

    %Request{}
    |> Request.changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Updates a request.

  ## Examples

      iex> update_request(request, %{field: new_value})
      {:ok, %Request{}}

      iex> update_request(request, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def update_request(%Request{} = request, attrs) do
    request
    |> Request.update_changeset(attrs)
    |> Repo.update()
  end

  @spec change_status(%Request{} | integer(), String.t()) :: {:ok, %Request{}} | {:error, any()}

  def change_status(%Request{status: new_status} = request, new_status) do
    {:ok, request}
  end

  def change_status(%Request{} = request, new_status) do
    request
    |> Changeset.cast(%{"status" => new_status}, [:status])
    |> Request.validate_status()
    |> Repo.update()
  end

  def change_status(request_id, new_status) do
    case get_request(request_id) do
      nil -> {:error, :not_found}
      request -> change_status(request, new_status)
    end
  end

  @doc """
  Deletes a request.

  ## Examples

      iex> delete_request(request)
      {:ok, %Request{}}

      iex> delete_request(request)
      {:error, %Ecto.Changeset{}}

  """
  def delete_request(%Request{} = request) do
    Repo.delete(request)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking request changes.

  ## Examples

      iex> change_request(request)
      %Ecto.Changeset{data: %Request{}}

  """
  def empty_request(%Request{} = request) do
    Request.empty_changeset(request)
  end

  def change_request(%Request{} = request, attrs \\ %{}) do
    Request.changeset(request, attrs)
  end

  def list_request_types_for_select do
    BeTeam.Requests.RequestType.list_request_types_for_select()
  end
end
