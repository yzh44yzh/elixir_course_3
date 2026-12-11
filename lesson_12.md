# Lesson 12

### Teams:

```
  def get_employee(id) do
    case Repo.get(Employee, id) do
      nil -> :not_found
      %Employee{} = empl -> {:ok, empl}
    end
  end

```

### auth_form.html.heex
```
<h1>Sign In</h1>

<.simple_form :let={f} for={%{}} action={~p"/sign_in"}>
  <.input field={f[:token]} type="text" label="Token" />
  <:actions>
    <.button>Enter</.button>
  </:actions>
</.simple_form>
```

### router
```
    get "/sign_in", EmployeeController, :sign_in
    post "/sign_in", EmployeeController, :sign_in_submit

  def get_curr_user(conn, _options) do
    case get_session(conn, :user_id) do
      nil -> nil
      id ->
        empl = BeTeam.Teams.get_employee!(id)
        assign(conn, :current_user, empl)
    end
  end

  pipeline :browser do
    ...
    plug :get_curr_user
  end
```

### employee_controller.ex
```
  def sign_in(conn, _) do
    render(conn, :auth_form, page_title: "Sign In")
  end

  def sign_in_submit(conn, attrs) do
    Logger.warning("sign_in_submit #{inspect(attrs)}")
    with {empl_id, ""} <- Integer.parse(attrs["token"]),
         {:ok, empl} <- Teams.get_employee(empl_id) do
      Logger.warning(inspect(empl))
      conn
      |> put_session(:user_id, empl_id)
      |> put_flash(:info, "Successfully logged in")
      |> redirect(to: ~p"/employees")
    else
      _ ->
        conn
        |> put_flash(:error, "Log in error")
        |> redirect(to: ~p"/sign_in")
    end
  end
```

### layouts app.html.heex
```
  <%= if @current_user do %>
  Logged in as <%= @current_user.first_name %>
  <% end %>
```
