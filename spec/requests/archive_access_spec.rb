# frozen_string_literal: true

RSpec.describe "User archive access" do
  fab!(:owner, :user)
  fab!(:member, :user)
  fab!(:moderator)
  fab!(:admin)

  def latest_archive_of(user)
    get "/export_csv/latest_user_archive/#{user.id}.json"
  end

  shared_examples "only the owner and admins" do
    it "refuses another member" do
      sign_in(member)
      latest_archive_of(owner)
      expect(response.status).to eq(403)
    end

    it "refuses a moderator, like core" do
      sign_in(moderator)
      latest_archive_of(owner)
      expect(response.status).to eq(403)
    end

    it "allows the owner" do
      sign_in(owner)
      latest_archive_of(owner)
      expect(response.status).to eq(200)
    end

    it "allows an admin" do
      sign_in(admin)
      latest_archive_of(owner)
      expect(response.status).to eq(200)
    end

    it "keeps the guardian answer in line with the endpoint" do
      expect(Guardian.new(member).can_export_entity?("user_archive", owner.id)).to eq(false)
      expect(Guardian.new(owner).can_export_entity?("user_archive", owner.id)).to eq(true)
      expect(Guardian.new(member).can_export_entity?("user_archive")).to eq(true)
    end
  end

  context "with the extended download on" do
    before do
      SiteSetting.legal_extended_user_download = true
      SiteSetting.legal_extended_user_download_admin = "admins_only"
    end

    include_examples "only the owner and admins"
  end

  context "with the extended download off" do
    before { SiteSetting.legal_extended_user_download = false }

    include_examples "only the owner and admins"
  end
end
