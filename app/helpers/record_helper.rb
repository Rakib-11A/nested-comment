module RecordHelper
  def dom_id_for_records(*records, prefix: nil)
    records.compact.map do |record|
      dom_id(record, prefix)
    end.join('_')
  end
end
