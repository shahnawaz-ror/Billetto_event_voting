require "test_helper"

class SessionsControllerTest < ActionDispatch::IntegrationTest
  test "should get login page" do
    get login_url
    assert_response :success
  end

  test "login succeeds with default credentials" do
    post login_url, params: { login_id: "admin", password: "Pass@1234" }
    assert_redirected_to events_url
  end

  test "login fails with invalid credentials" do
    post login_url, params: { login_id: "admin", password: "wrong-password" }
    assert_response :unprocessable_entity
  end
end
