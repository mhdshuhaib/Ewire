import 'package:equatable/equatable.dart';

class AddressModel extends Equatable {
  final String id;
  final String fullName;
  final String phoneNumber;
  final String streetAddress;
  final String? apartment;
  final String city;
  final String zipCode;
  final bool isDefault;

  const AddressModel({
    required this.id,
    required this.fullName,
    required this.phoneNumber,
    required this.streetAddress,
    this.apartment,
    required this.city,
    required this.zipCode,
    this.isDefault = false,
  });

  AddressModel copyWith({
    String? id,
    String? fullName,
    String? phoneNumber,
    String? streetAddress,
    String? apartment,
    String? city,
    String? zipCode,
    bool? isDefault,
  }) {
    return AddressModel(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      streetAddress: streetAddress ?? this.streetAddress,
      apartment: apartment ?? this.apartment,
      city: city ?? this.city,
      zipCode: zipCode ?? this.zipCode,
      isDefault: isDefault ?? this.isDefault,
    );
  }

  factory AddressModel.fromJson(Map<String, dynamic> json) {
    return AddressModel(
      id: json['id'] as String,
      fullName: json['fullName'] as String,
      phoneNumber: json['phoneNumber'] as String,
      streetAddress: json['streetAddress'] as String,
      apartment: json['apartment'] as String?,
      city: json['city'] as String,
      zipCode: json['zipCode'] as String,
      isDefault: json['isDefault'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'fullName': fullName,
      'phoneNumber': phoneNumber,
      'streetAddress': streetAddress,
      'apartment': apartment,
      'city': city,
      'zipCode': zipCode,
      'isDefault': isDefault,
    };
  }

  @override
  List<Object?> get props => [
        id,
        fullName,
        phoneNumber,
        streetAddress,
        apartment,
        city,
        zipCode,
        isDefault,
      ];
}
