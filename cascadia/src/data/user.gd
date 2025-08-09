class_name User extends Resource

@export var user_id : String
@export var user_name : String

func is_equal(other : User):
	return other.user_id == user_id
	
func is_local_user():
	return is_equal(Network.get_local_user())
