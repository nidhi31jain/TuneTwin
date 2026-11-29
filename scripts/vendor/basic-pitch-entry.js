// Bundled into www/vendor/basic-pitch.js by `npm run vendor`. Exposes Spotify's Basic Pitch (Apache-2.0) to the app.
import * as tf from '@tensorflow/tfjs';
import { BasicPitch, outputToNotesPoly, addPitchBendsToNoteEvents, noteFramesToTime } from '@spotify/basic-pitch';
window.TTBasicPitch = { tf, BasicPitch, outputToNotesPoly, addPitchBendsToNoteEvents, noteFramesToTime };
