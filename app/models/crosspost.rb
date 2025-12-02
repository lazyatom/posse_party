class Crosspost < ApplicationRecord
  belongs_to :post, touch: true, strict_loading: false
  belongs_to :account
  has_one :user, through: :account
  has_one :feed, through: :post

  enum :status, %i(ready skipped wip published failed)

  validates :post_id, uniqueness: {scope: :account_id}

  def notification_label
    account.notification_label
  end
end
