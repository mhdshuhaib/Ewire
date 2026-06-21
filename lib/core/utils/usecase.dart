import 'package:dartz/dartz.dart';
import 'failures.dart';

/// Base class for all Use Cases that return a [Future].
///
/// [Output] — the success return type.
/// [Params] — the input parameters. Use [NoParams] for parameterless use cases.
abstract class UseCase<Output, Params> {
  Future<Either<Failure, Output>> call(Params params);
}

/// Placeholder for use cases that require no input parameters.
class NoParams {
  const NoParams();
}
