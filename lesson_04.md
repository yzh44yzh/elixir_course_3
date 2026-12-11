# Lesson 0}

## Role Validations

```
defmodule BeTeam.Teams do
  def list_roles_for_select() do
    Repo.all(Role)
    |> Enum.map(fn role -> [key: role.name, value: role.id] end)
    # add invalid Role to check validation
    |> then(fn roles -> [[key: "Dreamer", value: "0"] | roles] end)
  end

defmodule BeTeam.Teams.Employee do
  def changeset(employee, attrs) do
    employee
    |> cast(attrs, [:first_name, :surname, :last_name, :description, :team_id])
    |> validate_required([:first_name, :surname, :last_name, :description, :team_id])
    |> validate_roles_not_empty(attrs)
    |> validate_roles(attrs)
  end

  def validate_roles_not_empty(%Ecto.Changeset{valid?: false} = cs, _attrs), do: cs

  def validate_roles_not_empty(%Ecto.Changeset{valid?: true} = cs, attrs) do
    case attrs["role_ids"] do
      [_|_] -> cs
      _ -> Ecto.Changeset.add_error(cs, :role_ids, "should be selected")
    end
  end

  def validate_roles(%Ecto.Changeset{valid?: false} = cs, _attrs), do: cs

  def validate_roles(
        %Ecto.Changeset{valid?: true} = cs,
        %{
          "role_ids" => role_ids,
          "roles" => roles
        }
      ) do
    if length(role_ids) == length(roles) do
      cs
    else
      invalid_role_ids = find_invalid_role_ids(role_ids, roles)
      Ecto.Changeset.add_error(
        cs,
        :role_ids,
        "invalid Role IDs: #{inspect(invalid_role_ids)}"
      )
    end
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
      end)
  end
```

## Employee Personal ID

Optional desription -- remove it from validate_required.

Migration:
```
mix ecto.gen.migration employee_pesonal_id

defmodule BeTeam.Repo.Migrations.EmployeePersonalId do
  use Ecto.Migration

  def change do
    alter table(:employees) do
      add :personal_id, :string
    end

    create unique_index(:employees, [:personal_id])
  end
end
```

Schema:
```
defmodule BeTeam.Teams.Employee
 |> cast(attrs, [:first_name, :surname, :last_name, :description, :team_id, :personal_i
d])
 |> validate_required([:first_name, :surname, :last_name, :team_id, :personal_id])
 |> unique_constraint(:personal_id)
```

Templates:
```
employee_form.html.heex
<.input field={f[:personal_id]} type="text" label="Personal ID" />

show.html.heex
  <:item title="Personal ID"><%= @employee.personal_id %></:item>
```

Do not add personal_id to index template.
We could also remove description from index.
