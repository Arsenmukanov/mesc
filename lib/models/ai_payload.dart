/// Wraps AI outputs with cache provenance for UX + analytics hooks.
class AiPayload<T> {
  const AiPayload({required this.value, required this.fromCache});

  final T value;
  final bool fromCache;
}
