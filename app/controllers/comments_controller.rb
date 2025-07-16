class CommentsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_comment
  def show

  end
  def edit
    # @comment = Comment.find(params[:id])
    # @commentable = @comment.commentable
  end

  def update
    if @comment.update(comment_params)
      redirect_to @comment, notice: "Comment was successfully updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end
  def destroy
    @comment.destroy
    respond_to do |format|
      format.turbo_stream {}
      format.html { redirect_to @comment.commentable, notice: "Comment was successfully destroyed." }
    end
  end
  private
  def set_comment
    @comment = current_user.comments.find(params[:id])
  end

    def comment_params
      params.require(:comment).permit(:body, :parent_id)
    end
end