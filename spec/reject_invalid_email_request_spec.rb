RSpec.describe "RejectInvalidEmailRequestTest" do
  let(:response) { @response }

  it "rejectsAnEmailThatIsNotValidJson" do
    when_a_body_that_is_not_json_is_posted

    then_the_response_is(400)
  end

  it "rejectsAnEmailRequestThatIsNotAPost" do
    when_a_get_request_is_sent

    then_the_response_is(405)
  end

  def when_a_body_that_is_not_json_is_posted
    @response = send_through_proxy(:post, body: "this is not json")
  end

  def when_a_get_request_is_sent
    @response = send_through_proxy(:get)
  end

  def then_the_response_is(status)
    expect(response.code).to eq(status.to_s)
  end
end
