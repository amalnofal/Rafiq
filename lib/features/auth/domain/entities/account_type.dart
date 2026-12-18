/// The kind of account a user registers.
enum AccountType {
  petOwner('PetOwner'),
  doctor('Doctor');

  const AccountType(this.apiValue);

  /// The value the server expects in the `role` field.
  final String apiValue;
}
