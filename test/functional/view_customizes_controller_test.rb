require File.expand_path('../../test_helper', __FILE__)

class ViewCustomizesControllerTest < ActionController::TestCase
  fixtures :users, :email_addresses, :user_preferences, :view_customizes

  def setup
    @request.session[:user_id] = 1 # admin
  end

  def test_index_shows_enabled_checkbox
    get :index

    assert_response :success
    assert_select 'form.view_customize-enabled[action=?]', '/view_customizes/1/update_enabled' do
      assert_select 'input[name=_method][value=patch]'
      assert_select 'input[type=checkbox][name=is_enabled][checked=checked]'
    end
    assert_select 'form.view_customize-enabled[action=?]', '/view_customizes/5/update_enabled' do
      assert_select 'input[type=checkbox][name=is_enabled]:not([checked])'
    end
  end

  def test_update_enabled_disables_and_redirects_to_list
    patch :update_enabled, :params => {:id => 1, :is_enabled => '0'}

    assert_redirected_to '/view_customizes'
    assert_equal false, ViewCustomize.find(1).is_enabled
  end

  def test_update_enabled_enables_with_ajax
    # Same Accept header as the list's jQuery call. A format=json parameter
    # would make Redmine treat it as an API request and ignore the session.
    @request.headers['Accept'] = 'application/json, text/javascript, */*; q=0.01'
    patch :update_enabled, :params => {:id => 5, :is_enabled => '1'}, :xhr => true

    assert_response :success
    assert_equal({'id' => 5, 'is_enabled' => true}, JSON.parse(response.body))
    assert_equal true, ViewCustomize.find(5).is_enabled
  end

  def test_update_enabled_leaves_other_attributes_untouched
    patch :update_enabled, :params => {:id => 1, :is_enabled => '0', :view_customize => {:code => 'changed'}}

    assert_equal 'code_001', ViewCustomize.find(1).code
  end

  def test_update_enabled_skips_validations
    ViewCustomize.where(:id => 1).update_all(:path_pattern => '(')

    patch :update_enabled, :params => {:id => 1, :is_enabled => '0'}

    assert_equal false, ViewCustomize.find(1).is_enabled
  end

  def test_update_enabled_without_value_is_rejected
    assert_raises(ActionController::ParameterMissing) do
      patch :update_enabled, :params => {:id => 1}
    end
    assert_equal true, ViewCustomize.find(1).is_enabled
  end

  def test_update_enabled_requires_admin
    @request.session[:user_id] = 2

    patch :update_enabled, :params => {:id => 1, :is_enabled => '0'}

    assert_response 403
    assert_equal true, ViewCustomize.find(1).is_enabled
  end
end
