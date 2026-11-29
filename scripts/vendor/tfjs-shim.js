// Smaller stand-in for '@tensorflow/tfjs': only what Basic Pitch needs (core ops + chained tensor methods,
// graph-model loader, WebGL + CPU backends).
export * from '@tensorflow/tfjs-core';
import '@tensorflow/tfjs-core/dist/public/chained_ops/register_all_chained_ops';
export * from '@tensorflow/tfjs-converter';
import '@tensorflow/tfjs-backend-webgl';
import '@tensorflow/tfjs-backend-cpu';
