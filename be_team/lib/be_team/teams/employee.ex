defmodule BeTeam.Teams.Employee do
  use Ecto.Schema
  import Ecto.Changeset

  alias BeTeam.Teams.Team
  alias BeTeam.Teams.Role

  @all_attributes [
    :first_name,
    :surname,
    :last_name,
    :date_of_birth,
    :description,
    :team_id,
    :lead_id,
    :personal_id
  ]

  @required_attributes [
    :first_name,
    :surname,
    :last_name,
    :date_of_birth,
    :team_id,
    :personal_id
  ]

  schema "employees" do
    field :first_name, :string
    field :last_name, :string
    field :surname, :string
    field :personal_id, :string
    field :date_of_birth, :date
    field :description, :string

    belongs_to :team, Team
    belongs_to :lead, __MODULE__
    many_to_many :roles, Role, join_through: "employees_to_roles", on_replace: :delete
    has_many :leaded_teams, Team, foreign_key: :lead_id

    timestamps()
  end

  @doc false
  def changeset(employee, attrs) do
    employee
    |> cast(attrs, @all_attributes)
    |> validate_required(@required_attributes)
    |> validate_roles_selected(attrs)
    |> validate_roles(attrs)
    |> unique_constraint(:personal_id)
    |> foreign_key_constraint(:lead_id)
  end

  def validate_roles_selected(cs, attrs) do
    case attrs["role_ids"] do
      [_ | _] -> cs
      _ -> Ecto.Changeset.add_error(cs, :role_ids, "should be selected")
    end
  end

  def validate_roles(cs, %{
        "role_ids" => role_ids,
        "roles" => roles
      }) do
    if length(role_ids) == length(roles) do
      cs
    else
      invalid_role_ids = find_invalid_role_ids(role_ids, roles)

      Ecto.Changeset.add_error(
        cs,
        :role_ids,
        "invalid role_ids: #{inspect(invalid_role_ids)}"
      )
    end
  end

  def validate_roles(cs, _attrs) do
    Ecto.Changeset.add_error(cs, :role_ids, "invalid roles")
  end

  def find_invalid_role_ids(role_ids, roles) do
    valid_role_ids = Enum.map(roles, fn role -> to_string(role.id) end)

    Enum.reduce(
      role_ids,
      [],
      fn id, acc ->
        if id in valid_role_ids do
          acc
        else
          [id | acc]
        end
      end
    )
  end
end
