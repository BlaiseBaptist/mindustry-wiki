// This wiki's server (packages/mindustry-serve: the shared static server plus the libraries).
import { serverBin as build } from './wiki-serve.mjs';

export const serverBin = () => build('mindustry-serve');
