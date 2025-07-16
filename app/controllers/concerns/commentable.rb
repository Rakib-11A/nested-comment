module Commentable
  extend ActiveSupport::Concern
  include ActionView::RecordIdentifier
  include RecordHelper

  included do
    before_action :authenticate_user!
  end

  def create
    @comment = @commentable.comments.new(comments_params.merge(user: current_user))

    respond_to do |format|
      if @comment.save
        format.turbo_stream do
          if @comment.parent_id.present?
            parent_comment = Comment.find(@comment.parent_id)
            render turbo_stream: [
              turbo_stream.append("#{dom_id(parent_comment)}_replies", partial: "comments/comment", locals: { comment: @comment }),
              turbo_stream.replace(dom_id_for_records(@commentable, @comment), "")
            ]
          else
            render turbo_stream: [
              turbo_stream.append("#{dom_id(@commentable)}_comments", partial: "comments/comment", locals: { comment: @comment }),
              turbo_stream.replace(dom_id_for_records(@commentable, Comment.new), partial: "comments/form", locals: { comment: Comment.new, commentable: @commentable })
            ]
          end
        end
        format.html { redirect_to @commentable, notice: "Comment created" }
      else
        format.turbo_stream do
          render turbo_stream: turbo_stream.replace(
            dom_id_for_records(@commentable, @comment),
            partial: "comments/form",
            locals: { comment: @comment, commentable: @commentable }
          )
        end
        format.html { redirect_to @commentable, alert: "Failed to comment" }
      end
    end
  end

  private

  def comments_params
    params.require(:comment).permit(:body, :parent_id)
  end
end
