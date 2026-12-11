defmodule BeTeamWeb.EmployeeController do
  use BeTeamWeb, :controller

  require Logger

  alias BeTeam.Teams
  alias BeTeam.Teams.Employee
  alias BeTeam.Teams.Search

  def index(conn, params) do
    employees =
      if params["role_id"] do
        Teams.list_employees_by_role_id(params["role_id"], [:lead])
      else
        Teams.list_employees([:lead])
      end

    roles = Teams.list_roles()

    current_role_id =
      Map.get(params, "role_id", "")
      |> Integer.parse()
      |> case do
        {id, ""} -> id
        _ -> nil
      end

    render(conn, :index,
      employees: employees,
      roles: roles,
      current_role_id: current_role_id,
      page_title: "Employees"
    )
  end

  def new(conn, _params) do
    changeset = Teams.change_employee(%Employee{})
    render(conn, :new, changeset: changeset, page_title: "Employees . New")
  end

  def create(conn, %{"employee" => employee_params}) do
    case Teams.create_employee(employee_params) do
      {:ok, employee} ->
        conn
        |> put_flash(:info, "Employee created successfully.")
        |> redirect(to: ~p"/employees/#{employee}")

      {:error, %Ecto.Changeset{} = changeset} ->
        render(conn, :new, changeset: changeset)
    end
  end

  def show(conn, %{"id" => id}) do
    employee = Teams.get_employee!(id, [:lead])
    render(conn, :show, employee: employee, page_title: "Employees")
  end

  def edit(conn, %{"id" => id}) do
    employee = Teams.get_employee!(id)
    changeset = Teams.change_employee(employee)
    render(conn, :edit, employee: employee, changeset: changeset, page_title: "Employees . Edit")
  end

  def update(conn, %{"id" => id, "employee" => employee_params}) do
    employee = Teams.get_employee!(id)

    case Teams.update_employee(employee, employee_params) do
      {:ok, employee} ->
        conn
        |> put_flash(:info, "Employee updated successfully.")
        |> redirect(to: ~p"/employees/#{employee}")

      {:error, %Ecto.Changeset{} = changeset} ->
        render(conn, :edit, employee: employee, changeset: changeset)
    end
  end

  def delete(conn, %{"id" => id}) do
    employee = Teams.get_employee!(id)
    {:ok, _employee} = Teams.delete_employee(employee)

    conn
    |> put_flash(:info, "Employee deleted successfully.")
    |> redirect(to: ~p"/employees")
  end

  def search_form(conn, _) do
    changeset = Search.empty_changeset()
    render(conn, :search_form, changeset: changeset, page_title: "Employees . Search")
  end

  def search_form_submit(conn, attr) do
    case Search.search(attr["search_employee"]) do
      {:ok, employees} ->
        render(conn, :search_results,
          employees: employees,
          page_title: "Employees . Search Result"
        )

      {:error, changeset} ->
        render(conn, :search_form, changeset: changeset, page_title: "Employees . Search")
    end
  end
end
