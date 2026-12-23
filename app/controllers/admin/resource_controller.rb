# Config-driven CRUD for admin-managed content. Subclasses declare the model, fields and list columns,
# so non-technical admins get a consistent form/table for every content type.
class Admin::ResourceController < Admin::BaseController
  class_attribute :resource_class, :title, :permitted, :columns, :fields, :order_by, :search_columns, :filter_param, :filter_values, :intro

  helper_method :resource_class, :title, :columns, :fields, :param_key, :list_path, :filter_param, :filter_values, :intro

  def index
    scope = resource_class.all
    scope = scope.where(filter_param => params[:filter]) if filter_param && filter_values&.include?(params[:filter])
    if params[:q].present? && search_columns.present?
      cond = search_columns.map { |c| "#{c} ILIKE :q" }.join(" OR ")
      scope = scope.where(cond, q: "%#{resource_class.sanitize_sql_like(params[:q])}%")
    end
    scope = scope.order(order_by || { id: :desc })
    @records, @page = paginate_info(scope)
    render "admin/resource/index"
  end

  def new
    @record = resource_class.new(defaults)
    render "admin/resource/new"
  end

  def create
    @record = resource_class.new(record_params)
    if @record.save
      after_save(@record)
      redirect_to list_path, notice: "#{title.singularize} created."
    else
      render "admin/resource/new", status: :unprocessable_entity
    end
  end

  def edit
    @record = resource_class.find(params[:id])
    render "admin/resource/edit"
  end

  def update
    @record = resource_class.find(params[:id])
    if @record.update(record_params)
      after_save(@record)
      redirect_to list_path, notice: "#{title.singularize} updated."
    else
      render "admin/resource/edit", status: :unprocessable_entity
    end
  end

  def destroy
    record = resource_class.find(params[:id])
    if record.destroy
      redirect_to list_path, notice: "Deleted."
    else
      redirect_to list_path, alert: record.errors.full_messages.to_sentence.presence || "Could not delete."
    end
  end

  private

  def param_key = resource_class.model_name.param_key
  def list_path = url_for(controller: controller_path, action: :index, only_path: true)
  def defaults = {}
  def after_save(_record); end
  def record_params = params.require(param_key).permit(*permitted)
end
