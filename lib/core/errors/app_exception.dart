/// Typed application exceptions for StockFlow business and storage errors.
sealed class AppException implements Exception {
  const AppException(this.message, {this.cause});

  final String message;
  final Object? cause;

  @override
  String toString() => '$runtimeType: $message';
}

/// Thrown when input fields or business rules fail validation.
final class ValidationException extends AppException {
  const ValidationException(super.message, {super.cause});
}

/// Thrown when attempting to sell more units than currently available.
final class InsufficientStockException extends AppException {
  const InsufficientStockException({
    required this.productName,
    required this.requested,
    required this.available,
  }) : super(
         'Insufficient stock for $productName: requested $requested, available $available.',
       );

  final String productName;
  final int requested;
  final int available;
}

/// Thrown when a requested entity cannot be located in storage.
final class NotFoundException extends AppException {
  const NotFoundException(super.message, {super.cause});
}

/// Thrown when local persistence operations fail.
final class StorageException extends AppException {
  const StorageException(super.message, {super.cause});
}

/// Thrown when remote catalog sync or health check fails.
final class NetworkSyncException extends AppException {
  const NetworkSyncException(super.message, {super.cause});
}
