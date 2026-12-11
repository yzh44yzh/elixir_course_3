defmodule BeTeam.Teams.SearchEmployee do
  use Ecto.Schema
  import Ecto.Changeset

  @all_attributes [
    :name,
    :personal_id,
    :description,
    :team_ids,
    :role_ids,
    :date_of_birth_from,
    :date_of_birth_to
  ]

  schema "search_employee" do
    field :name, :string
    field :personal_id, :string
    field :description, :string
    field :team_ids, {:array, :integer}
    field :role_ids, {:array, :integer}
    field :date_of_birth_from, :date
    field :date_of_birth_to, :date
  end

  def empty_changeset(schema) do
    schema
    |> cast(%{}, @all_attributes)
  end

  def changeset(schema, attrs) do
    schema
    |> cast(attrs, @all_attributes)
    |> validate_filter_not_empty()
  end

  def validate_filter_not_empty(changeset) do
    if Enum.empty?(changeset.changes) do
      Ecto.Changeset.add_error(
        changeset,
        :filter,
        "Filter should not be empty"
      )
    else
      changeset
    end
  end
end
