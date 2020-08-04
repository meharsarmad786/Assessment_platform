# Represents the different possible educational setting types which a school-type
# organisation can belong to. Schools are asked to provide this information as
# part of completing their organisation profile.
class EducationalSettingType

  def self.names
    [
      'Early years',
      'Primary',
      'Secondary',
      'Post16',
      'FE',
      'All-Through',
      'SEND',
      'PRU',
      'Youth Club',
      'Extra-curricular Organisation',
      'Other'
    ]
  end

end
