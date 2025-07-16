class Comment < ApplicationRecord
  include ActionView::RecordIdentifier

  belongs_to :user
  belongs_to :commentable, polymorphic: true
  has_rich_text :body

  belongs_to :parent, class_name: "Comment", optional: true
  has_many :replies, class_name: "Comment", foreign_key: "parent_id", dependent: :destroy

  # validates :body, presence: true

  after_create_commit do



    if parent_id.present?
      broadcast_append_to [commentable, :comments],
                          target: "#{dom_id(parent)}_replies"
    else
      broadcast_append_to [commentable, :comments],
                          target: "#{dom_id(commentable)}_comments"
    end
  end

  after_update_commit do
    broadcast_replace_to self
  end
  after_destroy_commit do
    broadcast_remove_to self
  end

  def depth_level
    parent ? parent.depth_level + 1 : 0
  end
end
