import 'package:tew/domain/entities/spare_part.dart';

class IssuanceItemDetails {
  final SparePart sparePart;
  final int quantity;

  const IssuanceItemDetails({required this.sparePart, required this.quantity});
}
