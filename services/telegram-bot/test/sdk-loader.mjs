// Replaces the platform's `sdk` module with an in-memory double in tests.
export async function resolve(specifier, context, next) {
  if (specifier === 'sdk') return { url: new URL('./fake-sdk.mjs', import.meta.url).href, shortCircuit: true };
  return next(specifier, context);
}
