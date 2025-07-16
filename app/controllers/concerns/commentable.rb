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
              turbo_stream.replace("comment_form_#{parent_comment.id}_#{@commentable.class.name.underscore}_#{@commentable.id}", "")
            ]
          else
            render turbo_stream: [
              turbo_stream.append("#{dom_id(@commentable)}_comments", partial: "comments/comment", locals: { comment: @comment }),
              turbo_stream.replace("comment_form_main_#{@commentable.class.name.underscore}_#{@commentable.id}", partial: "comments/form", locals: { comment: Comment.new, commentable: @commentable })
            ]
          end
        end
      else
        format.turbo_stream do
          form_id = "comment_form_#{@comment.parent_id || 'main'}_#{@commentable.class.name.underscore}_#{@commentable.id}"
          render turbo_stream: turbo_stream.replace(
            form_id,
            partial: "comments/form",
            locals: { comment: @comment, commentable: @commentable }
          )
        end
      end
    end
  end


  private

  def comments_params
    params.require(:comment).permit(:body, :parent_id)
  end
end
