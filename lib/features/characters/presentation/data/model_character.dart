class ModelCharater {
  int? id;
  String? name;
  String? status;
  String? species;
  String? type;
  String? gender;
  String? origin;
  String? location;
  String? image;
  String? url;
  DateTime? created;
  bool? favorite;

  ModelCharater({
    this.id,
    this.name,
    this.status,
    this.species,
    this.type,
    this.gender,
    this.origin,
    this.location,
    this.image,
    this.url,
    this.created,
    this.favorite = false,
  });

  ModelCharater.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    status = json['status'];
    species = json['species'];
    type = json['type'];
    gender = json['gender'];
    
    // Origin pode vir como String (SharedPreferences) ou Map (API)
    if (json['origin'] != null) {
      if (json['origin'] is String) {
        origin = json['origin'];
      } else if (json['origin'] is Map) {
        origin = json['origin']['name'];
      }
    }
    
    // Location pode vir como String (SharedPreferences) ou Map (API)
    if (json['location'] != null) {
      if (json['location'] is String) {
        location = json['location'];
      } else if (json['location'] is Map) {
        location = json['location']['name'];
      }
    }
    
    image = json['image'];
    url = json['url'];
    
    // Created pode vir como String ou já estar parseado
    if (json['created'] != null) {
      if (json['created'] is String) {
        created = DateTime.tryParse(json['created']);
      } else if (json['created'] is DateTime) {
        created = json['created'];
      }
    }
    
    favorite = json['favorite'] ?? false;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['status'] = status;
    data['species'] = species;
    data['type'] = type;
    data['gender'] = gender;
    data['origin'] = origin;
    data['location'] = location;
    data['image'] = image;
    data['url'] = url;
    data['created'] = created?.toIso8601String();
    data['favorite'] = favorite ?? false;
    return data;
  }

  @override
  String toString() {
    return 'ModelCharater(id: $id, name: $name, favorite: $favorite)';
  }
}