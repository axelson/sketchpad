defmodule SketchpadWeb.PageControllerTest do
  use SketchpadWeb.ConnCase

  test "GET / without a session shows the sign-in form", %{conn: conn} do
    conn = get(conn, ~p"/")
    html = html_response(conn, 200)
    assert html =~ ~s(id="login-form")
    assert html =~ "Please sign-in!"
  end
end
