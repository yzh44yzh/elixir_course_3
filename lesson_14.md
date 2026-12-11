# Lesson 14

"setup session for controller tests in one place" - done in lesson 13

### Router:
```
  def check_current_user(conn, _options) do
    case conn.assigns do
      %{current_user: _} ->
        conn

      _ ->
        conn
        |> put_flash(:error, "Auth Error")
        |> redirect(to: "/")
        |> halt()
    end
  end
```
Забыл `halt()`.

### TeamControllerTest:
```
  describe "index without auth" do
    @describetag :no_auth

      test "lists all teams", %{conn: conn} do
        conn = get(conn, ~p"/teams")
        assert html_response(conn, 302) =~ "redirected"
        assert redirected_to(conn) == ~p"/"
      end

      test "create new team form", %{conn: conn} do
        conn = get(conn, ~p"/teams/new")
        assert html_response(conn, 302) =~ "redirected"
        assert redirected_to(conn) == ~p"/"
      end
  end
```
