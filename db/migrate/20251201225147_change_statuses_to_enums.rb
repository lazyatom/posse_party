class ChangeStatusesToEnums < ActiveRecord::Migration[8.0]
  class Crosspost < ApplicationRecord
    enum :status, %i(ready skipped wip published failed)
  end

  class Invite < ApplicationRecord
    enum :status, %i(open accepted)
  end

  class Notification < ApplicationRecord
    enum :severity, %i(info warn success danger)
  end

  def up
    add_column :crossposts, :status_enum, :integer, default: 0, null: false
    add_column :invites, :status_enum, :integer, default: 0, null: false
    add_column :notifications, :severity_enum, :integer, default: 0, null: false

    [Crosspost, Invite, Notification].each(&:reset_column_information)

    Crosspost.find_each do |crosspost|
      crosspost.update_columns(status_enum: Crosspost.statuses[crosspost.status])
    end
    Invite.find_each do |invite|
      invite.update_columns(status_enum: Invite.statuses[invite.status])
    end
    Notification.find_each do |notification|
      notification.update_columns(severity_enum: Notification.severities[notification.severity])
    end

    remove_column :crossposts, :status
    remove_column :invites, :status
    remove_column :notifications, :severity
    rename_column :crossposts, :status_enum, :status
    rename_column :invites, :status_enum, :status
    rename_column :notifications, :severity_enum, :severity

    add_check_constraint(
      :invites,
      "status IN (#{Invite.statuses[:open]}, #{Invite.statuses[:accepted]})",
      name: "invites_status_valid"
    )
    add_check_constraint(
      :invites,
      "(status <> #{Invite.statuses[:open]}) OR (email IS NOT NULL AND email <> '')",
      name: "open_invites_require_email"
    )
    add_check_constraint(
      :invites,
      "(status <> #{Invite.statuses[:accepted]}) OR (received_by_id IS NOT NULL)",
      name: "accepted_invites_require_recipient"
    )
    add_check_constraint(
      :invites,
      "(status <> #{Invite.statuses[:accepted]}) OR (email IS NULL OR email = '')",
      name: "accepted_invites_require_blank_email"
    )
    add_check_constraint(
      :invites,
      "(received_by_id IS NULL) OR (status = #{Invite.statuses[:accepted]})",
      name: "received_by_only_for_accepted"
    )
  end

  def down
    add_column :crossposts, :status_string, :string, default: "ready", null: false
    add_column :invites, :status_string, :string, default: "pending", null: false
    add_column :notifications, :severity_string, :string, default: "info", null: false

    [Crosspost, Invite, Notification].each(&:reset_column_information)

    Crosspost.find_each do |crosspost|
      crosspost.update_columns(status_string: Crosspost.statuses.key(crosspost.status))
    end
    Invite.find_each do |invite|
      invite.update_columns(status_string: Invite.statuses.key(invite.status))
    end
    Notification.find_each do |notification|
      notification.update_columns(severity_string: Notification.severities.key(notification.severity))
    end

    remove_column :crossposts, :status
    remove_column :invites, :status
    remove_column :notifications, :severity
    rename_column :crossposts, :status_string, :status
    rename_column :invites, :status_string, :status
    rename_column :notifications, :severity_string, :severity

    add_check_constraint(
      :invites,
      "status IN ('open', 'accepted')",
      name: "invites_status_valid"
    )
    add_check_constraint(
      :invites,
      "(status <> 'open') OR (email IS NOT NULL AND email <> '')",
      name: "open_invites_require_email"
    )
    add_check_constraint(
      :invites,
      "(status <> 'accepted') OR (received_by_id IS NOT NULL)",
      name: "accepted_invites_require_recipient"
    )
    add_check_constraint(
      :invites,
      "(status <> 'accepted') OR (email IS NULL OR email = '')",
      name: "accepted_invites_require_blank_email"
    )
    add_check_constraint(
      :invites,
      "(received_by_id IS NULL) OR (status = 'accepted')",
      name: "received_by_only_for_accepted"
    )
  end
end
