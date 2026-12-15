// Compiles a dart2wasm-generated main module from `source` which can then
// be instantiated via the `instantiate` method.
//
// `source` needs to be a `Response` object (or promise thereof) e.g. created
// via the `fetch()` JS API.
export async function compileStreaming(source) {
  const builtins = {builtins: ['js-string'], importedStringConstants: ''};
  return new CompiledApp(
      await _compileStreaming(source, builtins), builtins);
}

// Compiles a dart2wasm-generated wasm module from `bytes` which is then
// instantiable via the `instantiate` method.
export async function compile(bytes) {
  const builtins = {builtins: ['js-string'], importedStringConstants: ''};
  return new CompiledApp(await WebAssembly.compile(bytes, builtins), builtins);
}

let _isCompileStreamingSupported;
async function _compileStreaming(source, builtins) {
  _isCompileStreamingSupported ??= WebAssembly.compileStreaming(
    new Response(
      new Uint8Array([0,97,115,109,1,0,0,0,1,4,1,96,0,0,2,23,1,14,119,97,115,109,58,106,115,45,115,116,114,105,110,103,4,99,97,115,116,0,0]),
      {headers: {'Content-Type': 'application/wasm'}},
    ),
    builtins,
  ).then(() => false, (e) => e instanceof WebAssembly.CompileError);
  if (await _isCompileStreamingSupported) {
    return WebAssembly.compileStreaming(source, builtins);
  }
  return WebAssembly.compile(await (await source).arrayBuffer(), builtins);
}

class CompiledApp {
  constructor(module, builtins) {
    this.module = module;
    this.builtins = builtins;
  }

  // The second argument is an options object containing:
  // `loadDeferredModules` is a JS function that takes an array of module names
  //   matching wasm files produced by the dart2wasm compiler. It also takes a
  //   callback that should be invoked for each loaded module with 2 arguments:
  //   (1) the module name, (2) the loaded module in a format supported by
  //   `WebAssembly.compile` or `WebAssembly.compileStreaming`. The callback
  //   returns a Promise that resolves when the module is instantiated.
  //   loadDeferredModules should return a Promise that resolves when all the
  //   modules have been loaded and the callback promises have resolved.
  // `loadDeferredId` is a JS function that takes load ID produced by the
  //   compiler when the `use-load-ids` option is passed. Each load ID maps to
  //   one or more wasm files as specified in the emitted JSON file. It also
  //   takes a callback that should be invoked for each loaded module with 2
  //   arguments: (1) the module name, (2) the loaded module in a format
  //   supported by `WebAssembly.compile` or `WebAssembly.compileStreaming`.
  //   The callback returns a Promise that resolves when the module is
  //   instantiated.
  //   loadDeferredId should return a Promise that resolves when all the
  //   modules have been loaded and the callback promises have resolved.
  async instantiate(additionalImports, {loadDeferredModules, loadDeferredId} = {}) {
    let dartInstance;

    // Prints to the console
    function printToConsole(value) {
      if (typeof dartPrint == "function") {
        dartPrint(value);
        return;
      }
      if (typeof console == "object" && typeof console.log != "undefined") {
        console.log(value);
        return;
      }
      if (typeof print == "function") {
        print(value);
        return;
      }

      throw "Unable to print message: " + value;
    }

    // A special symbol attached to functions that wrap Dart functions.
    const jsWrappedDartFunctionSymbol = Symbol("JSWrappedDartFunction");

    function finalizeWrapper(dartFunction, wrapped) {
      wrapped.dartFunction = dartFunction;
      wrapped[jsWrappedDartFunctionSymbol] = true;
      return wrapped;
    }

    // Imports
    const dart2wasm = {
            AB: x0 => new Int16Array(x0),
      AC: (o, start, length) => new Uint8ClampedArray(o.buffer, o.byteOffset + start, length),
      AD: x0 => x0.screen,
      AE: (x0,x1) => x0.get(x1),
      AF: x0 => x0.changedTouches,
      AG: (x0,x1) => globalThis.fetch(x0,x1),
      AH: x0 => x0.value,
      AI: x0 => x0.style,
      AJ: x0 => x0.Segmenter,
      AK: (x0,x1) => new Blob(x0,x1),
      AL: (x0,x1) => { x0.innerText = x1 },
      AM: x0 => x0.rasterStartMilliseconds,
      AN: (x0,x1) => { x0.loop = x1 },
      AO: x0 => x0.isDirectory,
      B: s => printToConsole(s),
      BB: x0 => new Uint16Array(x0),
      BC: (o, start, length) => new Uint8Array(o.buffer, o.byteOffset + start, length),
      BD: o => {
        if (o === null || o === undefined) return 0;
        if (typeof(o) === 'string') return 1;
        return 2;
      },
      BE: (o, p) => p in o,
      BF: x0 => x0.key,
      BG: (x0,x1) => x0.get(x1),
      BH: x0 => x0.selectionDirection,
      BI: (x0,x1) => { x0.download = x1 },
      BJ: () => new TextDecoder(),
      BK: x0 => globalThis.URL.createObjectURL(x0),
      BL: x0 => x0.offsetY,
      BM: x0 => x0.imageBitmaps,
      BN: (x0,x1) => { x0.volume = x1 },
      BO: (x0,x1) => x0[x1],
      C: Function.prototype.call.bind(Number.prototype.toString),
      CB: (jsArray, jsArrayOffset, wasmArray, wasmArrayOffset, length) => {
        const getValue = dartInstance.exports.$wasmI16ArrayGet;
        for (let i = 0; i < length; i++) {
          jsArray[jsArrayOffset + i] = getValue(wasmArray, wasmArrayOffset + i);
        }
      },
      CC: (o, start, length) => new Int8Array(o.buffer, o.byteOffset + start, length),
      CD: x0 => x0.tabIndex,
      CE: (x0,x1) => { x0.textContent = x1 },
      CF: x0 => x0.identifier,
      CG: (wasmFunction,f) => finalizeWrapper(f, function(x0,x1,x2) { return wasmFunction(f,arguments.length,x0,x1,x2) }),
      CH: x0 => x0.selectionStart,
      CI: (x0,x1) => { x0.href = x1 },
      CJ: (a, l) => a.length = l,
      CK: x0 => x0.content,
      CL: x0 => x0.offsetX,
      CM: (x0,x1) => { x0.height = x1 },
      CN: (x0,x1) => { x0.muted = x1 },
      CO: x0 => x0.length,
      D: Function.prototype.call.bind(BigInt.prototype.toString),
      DB: x0 => new Int32Array(x0),
      DC: (x0,x1) => x0.querySelector(x1),
      DD: (x0,x1) => x0.contains(x1),
      DE: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      DF: x0 => x0.touches,
      DG: (x0,x1) => x0.forEach(x1),
      DH: x0 => x0.selectionEnd,
      DI: (x0,x1) => x0.createElement(x1),
      DJ: (x0,x1,x2,x3) => x0.sendCommand(x1,x2,x3),
      DK: o => o.byteLength,
      DL: x0 => x0.button,
      DM: (x0,x1) => { x0.width = x1 },
      DN: (x0,x1) => { x0.src = x1 },
      DO: x0 => x0.items,
      E: (exn) => {
        let stackString = exn.toString();
        let frames = stackString.split('\n');
        let drop = 4;
        if (frames[0].startsWith('Error')) {
            drop += 1;
        }
        return frames.slice(drop).join('\n');
      },
      EB: (jsArray, jsArrayOffset, wasmArray, wasmArrayOffset, length) => {
        const getValue = dartInstance.exports.$wasmI32ArrayGet;
        for (let i = 0; i < length; i++) {
          jsArray[jsArrayOffset + i] = getValue(wasmArray, wasmArrayOffset + i);
        }
      },
      EC: (x0,x1) => x0.item(x1),
      ED: x0 => x0.activeElement,
      EE: x0 => x0.matches,
      EF: x0 => x0.pressure,
      EG: x0 => x0.name,
      EH: (x0,x1) => { x0.name = x1 },
      EI: (x0,x1) => ({body: x0,tag: x1}),
      EJ: () => globalThis.PdfiumWasmCommunicator,
      EK: (x0,x1) => x0.writeText(x1),
      EL: x0 => x0.classList,
      EM: x0 => x0.convertToBlob(),
      EN: x0 => x0.message,
      EO: x0 => x0.dataTransfer,
      F: () => new Error().stack,
      FB: x0 => new Uint32Array(x0),
      FC: x0 => x0.length,
      FD: x0 => x0.parentNode,
      FE: (x0,x1) => x0.matchMedia(x1),
      FF: x0 => x0.tiltY,
      FG: x0 => x0.statusText,
      FH: (x0,x1) => { x0.placeholder = x1 },
      FI: (x0,x1) => new Notification(x0,x1),
      FJ: (a, i) => a.splice(i, 1),
      FK: x0 => x0.clipboard,
      FL: (x0,x1) => { x0.height = x1 },
      FM: (x0,x1,x2) => new ImageData(x0,x1,x2),
      FN: x0 => x0.code,
      FO: x0 => x0.extraAssets,
      G: s => JSON.stringify(s),
      GB: x0 => new Float32Array(x0),
      GC: (x0,x1) => x0.querySelectorAll(x1),
      GD: x0 => x0.tagName,
      GE: x0 => x0.matches,
      GF: x0 => x0.tiltX,
      GG: x0 => x0.url,
      GH: (x0,x1) => { x0.autocomplete = x1 },
      GI: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      GJ: a => a.pop(),
      GK: x0 => x0.navigator,
      GL: (x0,x1) => { x0.width = x1 },
      GM: (x0,x1) => x0.getContext(x1),
      GN: x0 => x0.error,
      GO: x0 => x0.fontManifest,
      H: Function.prototype.call.bind(Number.prototype.toString),
      HB: (jsArray, jsArrayOffset, wasmArray, wasmArrayOffset, length) => {
        const getValue = dartInstance.exports.$wasmF32ArrayGet;
        for (let i = 0; i < length; i++) {
          jsArray[jsArrayOffset + i] = getValue(wasmArray, wasmArrayOffset + i);
        }
      },
      HC: (x0,x1) => x0.getAttribute(x1),
      HD: x0 => x0.target,
      HE: o => typeof o === 'function' && o[jsWrappedDartFunctionSymbol] === true,
      HF: x0 => x0.pointerType,
      HG: x0 => x0.status,
      HH: (x0,x1) => { x0.type = x1 },
      HI: (x0,x1) => { x0.onclick = x1 },
      HJ: (x0,x1,x2) => x0.insertBefore(x1,x2),
      HK: x0 => x0.close(),
      HL: x0 => x0.style,
      HM: (x0,x1) => new OffscreenCanvas(x0,x1),
      HN: (x0,x1) => x0.start(x1),
      HO: x0 => x0.assetManifest,
      I: Function.prototype.call.bind(String.prototype.indexOf),
      IB: x0 => new Float64Array(x0),
      IC: x0 => x0.remove(),
      ID: x0 => x0.clientY,
      IE: f => f.dartFunction,
      IF: x0 => x0.pointerId,
      IG: x0 => x0.getReader(),
      IH: (x0,x1) => { x0.name = x1 },
      II: x0 => x0.focus(),
      IJ: x0 => x0.id,
      IK: x0 => x0.close(),
      IL: x0 => x0.sheet,
      IM: x0 => x0.allocationSize(),
      IN: (x0,x1) => x0.end(x1),
      IO: x0 => x0.buildConfig,
      J: (s, p, i) => s.lastIndexOf(p, i),
      JB: (jsArray, jsArrayOffset, wasmArray, wasmArrayOffset, length) => {
        const getValue = dartInstance.exports.$wasmF64ArrayGet;
        for (let i = 0; i < length; i++) {
          jsArray[jsArrayOffset + i] = getValue(wasmArray, wasmArrayOffset + i);
        }
      },
      JC: (x0,x1) => x0.appendChild(x1),
      JD: x0 => x0.clientX,
      JE: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      JF: x0 => x0.getCoalescedEvents(),
      JG: x0 => x0.read(),
      JH: (x0,x1) => { x0.placeholder = x1 },
      JI: x0 => x0.close(),
      JJ: x0 => x0.offsetHeight,
      JK: (o, p, v) => o[p] = v,
      JL: x0 => x0.head,
      JM: (x0,x1) => x0.copyTo(x1),
      JN: x0 => x0.length,
      JO: x0 => x0.length,
      K: (exn) => {
        if (exn instanceof Error) {
          return exn.stack;
        } else {
          return null;
        }
      },
      KB: x0 => new ArrayBuffer(x0),
      KC: (x0,x1) => x0.append(x1),
      KD: (x0,x1,x2) => x0.addEventListener(x1,x2),
      KE: (wasmFunction,f) => finalizeWrapper(f, function(x0,x1) { return wasmFunction(f,arguments.length,x0,x1) }),
      KF: s => s.trimLeft(),
      KG: x0 => x0.value,
      KH: (x0,x1) => { x0.scrollTop = x1 },
      KI: () => globalThis.window,
      KJ: x0 => x0.offsetWidth,
      KK: x0 => x0.height,
      KL: () => globalThis.document,
      KM: (x0,x1) => { x0.height = x1 },
      KN: x0 => x0.buffered,
      KO: x0 => x0.getReader(),
      L: o => o === undefined,
      LB: (x0,x1,x2) => new Uint8Array(x0,x1,x2),
      LC: (x0,x1,x2,x3) => x0.setProperty(x1,x2,x3),
      LD: (x0,x1,x2) => x0.setAttribute(x1,x2),
      LE: (p, s, f) => p.then(s, (e) => f(e, e === undefined)),
      LF: (x0,x1) => x0[x1],
      LG: x0 => x0.done,
      LH: (x0,x1,x2) => x0.setSelectionRange(x1,x2),
      LI: () => globalThis.Notification.permission,
      LJ: x0 => x0.stopPropagation(),
      LK: x0 => x0.width,
      LL: x0 => new Blob(x0),
      LM: (x0,x1) => { x0.width = x1 },
      LN: x0 => x0.videoWidth,
      LO: x0 => x0.value,
      M: o => String(o),
      MB: (x0,x1,x2) => new DataView(x0,x1,x2),
      MC: x0 => x0.style,
      MD: (x0,x1) => x0.closest(x1),
      ME: (o, i) => o[i],
      MF: x0 => x0.index,
      MG: x0 => x0.cancel(),
      MH: (x0,x1,x2) => x0.setSelectionRange(x1,x2),
      MI: (ms, c) =>
      setInterval(() => dartInstance.exports.$invokeCallback(c), ms),
      MJ: x0 => x0.disabled,
      MK: (x0,x1,x2,x3,x4,x5) => x0.createImageBitmap(x1,x2,x3,x4,x5),
      ML: x0 => globalThis.URL.revokeObjectURL(x0),
      MM: (x0,x1) => x0.toDataURL(x1),
      MN: x0 => x0.videoHeight,
      MO: x0 => x0.done,
      N: (c) =>
      queueMicrotask(() => dartInstance.exports.$invokeCallback(c)),
      NB: (o, p) => o[p],
      NC: x0 => x0.debugShowSemanticsNodes,
      ND: (ms, c) =>
      setTimeout(() => dartInstance.exports.$invokeCallback(c),ms),
      NE: o => o.length,
      NF: s => s.toUpperCase(),
      NG: x0 => x0.body,
      NH: s => {
        if (/[[\]{}()*+?.\\^$|]/.test(s)) {
            s = s.replace(/[[\]{}()*+?.\\^$|]/g, '\\$&');
        }
        return s;
      },
      NI: () => Date.now(),
      NJ: (x0,x1) => { x0.min = x1 },
      NK: (x0,x1,x2) => x0.createImageBitmap(x1,x2),
      NL: (x0,x1) => { x0.target = x1 },
      NM: (x0,x1,x2,x3) => x0.drawImage(x1,x2,x3),
      NN: x0 => x0.duration,
      NO: x0 => x0.read(),
      O: (x0,x1) => x0.didCreateEngineInitializer(x1),
      OB: (o) => new DataView(o.buffer, o.byteOffset, o.byteLength),
      OC: o => o,
      OD: (handle) => clearTimeout(handle),
      OE: o => {
        if (o === undefined) return 1;
        var type = typeof o;
        if (type === 'boolean') return 2;
        if (type === 'number') return 3;
        if (type === 'string') return 4;
        if (o instanceof Array) return 5;
        if (ArrayBuffer.isView(o)) {
          if (o instanceof Int8Array) return 6;
          if (o instanceof Uint8Array) return 7;
          if (o instanceof Uint8ClampedArray) return 8;
          if (o instanceof Int16Array) return 9;
          if (o instanceof Uint16Array) return 10;
          if (o instanceof Int32Array) return 11;
          if (o instanceof Uint32Array) return 12;
          if (o instanceof Float32Array) return 13;
          if (o instanceof Float64Array) return 14;
          if (o instanceof DataView) return 15;
        }
        if (o instanceof ArrayBuffer) return 16;
        // Feature check for `SharedArrayBuffer` before doing a type-check.
        if (globalThis.SharedArrayBuffer !== undefined &&
            o instanceof SharedArrayBuffer) {
            return 17;
        }
        if (o instanceof Promise) return 18;
        return 19;
      },
      OF: x0 => x0.pop(),
      OG: x0 => x0.headers,
      OH: x0 => x0.keyCode,
      OI: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      OJ: (x0,x1) => { x0.max = x1 },
      OK: (x0,x1) => x0.createImageBitmap(x1),
      OL: (x0,x1,x2) => globalThis.crypto.subtle.encrypt(x0,x1,x2),
      OM: (x0,x1,x2,x3,x4,x5,x6,x7,x8,x9) => x0.drawImage(x1,x2,x3,x4,x5,x6,x7,x8,x9),
      ON: (x0,x1) => { x0.playsInline = x1 },
      OO: x0 => x0.body,
      P: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      PB: Function.prototype.call.bind(Object.getOwnPropertyDescriptor(DataView.prototype, 'byteLength').get),
      PC: o => {
        if (o === undefined || o === null) return 0;
        if (typeof o === 'boolean') return 1;
        return 2;
      },
      PD: x0 => x0.maxTouchPoints,
      PE: x0 => x0.language,
      PF: x0 => x0.flags,
      PG: x0 => x0.signal,
      PH: (x0,x1) => x0.scrollIntoView(x1),
      PI: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      PJ: (x0,x1) => { x0.disabled = x1 },
      PK: x0 => new Blob(x0),
      PL: (x0,x1) => { x0.height = x1 },
      PM: (x0,x1) => x0.getContext(x1),
      PN: (x0,x1) => { x0.controls = x1 },
      PO: x0 => x0.assetBase,
      Q: (wasmFunction,f) => finalizeWrapper(f, function() { return wasmFunction(f,arguments.length) }),
      QB: o => o.byteOffset,
      QC: (x0,x1) => x0.warn(x1),
      QD: x0 => x0.platform,
      QE: (x0,x1,x2,x3) => x0.register(x1,x2,x3),
      QF: (a, s) => a.join(s),
      QG: () => typeof dartUseDateNowForTicks !== "undefined",
      QH: x0 => x0.multiViewEnabled,
      QI: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      QJ: (x0,x1) => { x0.scrollLeft = x1 },
      QK: x0 => x0.close(),
      QL: (x0,x1) => { x0.width = x1 },
      QM: x0 => x0.format,
      QN: (x0,x1) => { x0.autoplay = x1 },
      QO: x0 => x0.loader,
      R: (x0,x1) => ({initializeEngine: x0,autoStart: x1}),
      RB: o => o.buffer,
      RC: x0 => x0.console,
      RD: s => new Date(s * 1000).getTimezoneOffset() * 60,
      RE: () => globalThis.window.FinalizationRegistry,
      RF: (x0,x1) => x0.error(x1),
      RG: () => Date.now(),
      RH: (x0,x1) => x0.replaceWith(x1),
      RI: (x0,x1) => { x0.onerror = x1 },
      RJ: (x0,x1) => { x0.spellcheck = x1 },
      RK: x0 => x0.naturalHeight,
      RL: (x0,x1) => { x0.border = x1 },
      RM: (x0,x1,x2,x3,x4) => x0.getImageData(x1,x2,x3,x4),
      RN: (x0,x1) => { x0.id = x1 },
      RO: () => globalThis._flutter,
      S: (wasmFunction,f) => finalizeWrapper(f, function(x0,x1) { return wasmFunction(f,arguments.length,x0,x1) }),
      SB: Function.prototype.call.bind(DataView.prototype.getUint8),
      SC: () => globalThis.window,
      SD: Date.now,
      SE: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      SF: () => globalThis.console,
      SG: () => 1000 * performance.now(),
      SH: (x0,x1) => { x0.className = x1 },
      SI: (x0,x1) => { x0.onclose = x1 },
      SJ: (x0,x1) => { x0.disabled = x1 },
      SK: x0 => x0.naturalWidth,
      SL: (x0,x1) => { x0.allow = x1 },
      SM: x0 => x0.data,
      SN: (x0,x1) => { x0.currentTime = x1 },
      T: x0 => new Promise(x0),
      TB: (b, o) => new DataView(b, o),
      TC: (o, c) => o instanceof c,
      TD: (x0,x1) => x0.contains(x1),
      TE: x0 => new window.FinalizationRegistry(x0),
      TF: s => s.trimRight(),
      TG: (x0,x1) => x0.requestAnimationFrame(x1),
      TH: (x0,x1) => { x0.tabIndex = x1 },
      TI: (x0,x1) => { x0.onmessage = x1 },
      TJ: (x0,x1,x2,x3) => x0.replaceState(x1,x2,x3),
      TK: (x0,x1) => { x0.src = x1 },
      TL: (x0,x1) => { x0.srcdoc = x1 },
      TM: secondsSinceEpoch => {
        const date = new Date(secondsSinceEpoch * 1000);
        const match = /\((.*)\)/.exec(date.toString());
        if (match == null) {
            // This should never happen on any recent browser.
            return '';
        }
        return match[1];
      },
      TN: x0 => x0.currentTime,
      U: (x0,x1,x2) => x0.call(x1,x2),
      UB: (b, o, l) => new DataView(b, o, l),
      UC: (x0,x1) => x0.exec(x1),
      UD: (decoder, codeUnits) => decoder.decode(codeUnits),
      UE: (x0,x1) => x0.unregister(x1),
      UF: x0 => x0.blur(),
      UG: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      UH: (x0,x1) => { x0.action = x1 },
      UI: (x0,x1) => x0.send(x1),
      UJ: x0 => x0.state,
      UK: x0 => x0.displayHeight,
      UL: x0 => x0.abort(),
      UM: (x0,x1,x2,x3) => ({name: x0,hash: x1,salt: x2,iterations: x3}),
      UN: (x0,x1) => { x0.playbackRate = x1 },
      V: (constructor, args) => {
        const factoryFunction = constructor.bind.apply(
            constructor, [null, ...args]);
        return new factoryFunction();
      },
      VB: Function.prototype.call.bind(DataView.prototype.getFloat64),
      VC: x0 => x0.length,
      VD: () => new TextDecoder("utf-8", {fatal: true}),
      VE: x0 => x0.preventDefault(),
      VF: x0 => x0.button,
      VG: x0 => x0.now(),
      VH: (x0,x1) => { x0.method = x1 },
      VI: (o, t) => typeof o === t,
      VJ: x0 => x0.history,
      VK: x0 => x0.displayWidth,
      VL: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      VM: (x0,x1,x2,x3) => x0.slice(x1,x2,x3),
      VN: x0 => x0.pause(),
      W: x0 => new Array(x0),
      WB: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Float64Array) return 1;
        return 2;
      },
      WC: (x0,x1) => { x0.lastIndex = x1 },
      WD: () => new TextDecoder("utf-8", {fatal: false}),
      WE: x0 => x0.parent,
      WF: (x0,x1) => x0.prepend(x1),
      WG: x0 => x0.performance,
      WH: (x0,x1) => { x0.noValidate = x1 },
      WI: x0 => x0.data,
      WJ: x0 => x0.href,
      WK: x0 => x0.duration,
      WL: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      WM: () => new XMLHttpRequest(),
      WN: x0 => x0.play(),
      X: o => [o],
      XB: Function.prototype.call.bind(DataView.prototype.setFloat64),
      XC: (s, m) => {
        try {
          return new RegExp(s, m);
        } catch (e) {
          return String(e);
        }
      },
      XD: (a, i, v) => a[i] = v,
      XE: x0 => x0.timeStamp,
      XF: x0 => x0.parentElement,
      XG: (map, o) => map.get(o),
      XH: x0 => x0.click(),
      XI: x0 => new WebSocket(x0),
      XJ: x0 => x0.location,
      XK: (x0,x1) => ({frameIndex: x0,completeFramesOnly: x1}),
      XL: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      XM: (x0,x1,x2,x3) => x0.open(x1,x2,x3),
      XN: x0 => x0.message,
      Y: (o0, o1) => [o0, o1],
      YB: (t, s) => t.set(s),
      YC: o => o instanceof RegExp,
      YD: (jsArray, jsArrayOffset, wasmArray, wasmArrayOffset, length) => {
        const setValue = dartInstance.exports.$wasmI8ArraySet;
        for (let i = 0; i < length; i++) {
          setValue(wasmArray, wasmArrayOffset + i, jsArray[jsArrayOffset + i]);
        }
      },
      YE: (x0,x1) => x0.hasAttribute(x1),
      YF: x0 => x0.innerHeight,
      YG: (x0,x1,x2,x3) => x0.pushState(x1,x2,x3),
      YH: (x0,x1) => x0.getElementsByClassName(x1),
      YI: (x0,x1) => x0.getRandomValues(x1),
      YJ: (x0,x1) => x0.assign(x1),
      YK: (x0,x1) => x0.decode(x1),
      YL: (x0,x1) => x0.removeChild(x1),
      YM: x0 => x0.send(),
      YN: x0 => x0.userAgent,
      Z: (o0, o1, o2) => [o0, o1, o2],
      ZB: Function.prototype.call.bind(DataView.prototype.setFloat32),
      ZC: (string, times) => string.repeat(times),
      ZD: (jsArray, jsArrayOffset, wasmArray, wasmArrayOffset, length) => {
        const setValue = dartInstance.exports.$wasmI16ArraySet;
        for (let i = 0; i < length; i++) {
          setValue(wasmArray, wasmArrayOffset + i, jsArray[jsArrayOffset + i]);
        }
      },
      ZE: x0 => x0.type,
      ZF: x0 => x0.innerWidth,
      ZG: x0 => x0.history,
      ZH: (x0,x1) => x0.dispatchEvent(x1),
      ZI: () => globalThis.crypto,
      ZJ: (x0,x1,x2,x3) => ({name: x0,iv: x1,additionalData: x2,tagLength: x3}),
      ZK: x0 => x0.image,
      ZL: (o, a) => o + a,
      ZM: x0 => x0.type,
      ZN: (x0,x1,x2,x3) => x0.open(x1,x2,x3),
      a: (o0, o1, o2, o3) => [o0, o1, o2, o3],
      aB: Function.prototype.call.bind(DataView.prototype.getFloat32),
      aC: x0 => x0.dotAll,
      aD: (jsArray, jsArrayOffset, wasmArray, wasmArrayOffset, length) => {
        const setValue = dartInstance.exports.$wasmI32ArraySet;
        for (let i = 0; i < length; i++) {
          setValue(wasmArray, wasmArrayOffset + i, jsArray[jsArrayOffset + i]);
        }
      },
      aE: (x0,x1) => x0.getModifierState(x1),
      aF: x0 => x0.height,
      aG: (x0,x1,x2,x3) => x0.replaceState(x1,x2,x3),
      aH: (x0,x1) => x0.createEvent(x1),
      aI: l => new DataView(new ArrayBuffer(l)),
      aJ: (x0,x1,x2) => globalThis.crypto.subtle.decrypt(x0,x1,x2),
      aK: x0 => x0.close(),
      aL: x0 => x0.children,
      aM: x0 => x0.response,
      aN: (x0,x1) => x0.getItem(x1),
      b: (x0,x1,x2) => { x0[x1] = x2 },
      bB: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Float32Array) return 1;
        return 2;
      },
      bC: x0 => x0.unicode,
      bD: (s) => +s,
      bE: x0 => x0.buttons,
      bF: x0 => x0.width,
      bG: o => {
        const proto = Object.getPrototypeOf(o);
        return proto === Object.prototype || proto === null;
      },
      bH: (x0,x1,x2,x3) => x0.initEvent(x1,x2,x3),
      bI: x0 => x0.debugSkipFontRetryDelay,
      bJ: (x0,x1,x2,x3,x4) => globalThis.crypto.subtle.importKey(x0,x1,x2,x3,x4),
      bK: (x0,x1,x2,x3,x4) => ({type: x0,data: x1,premultiplyAlpha: x2,colorSpaceConversion: x3,preferAnimation: x4}),
      bL: x0 => x0.firstChild,
      bM: (x0,x1) => { x0.responseType = x1 },
      bN: x0 => x0.localStorage,
      c: o => o,
      cB: Function.prototype.call.bind(DataView.prototype.getUint32),
      cC: x0 => x0.ignoreCase,
      cD: s => {
        if (!/^\s*[+-]?(?:Infinity|NaN|(?:\.\d+|\d+(?:\.\d*)?)(?:[eE][+-]?\d+)?)\s*$/.test(s)) {
          return NaN;
        }
        return parseFloat(s);
      },
      cE: x0 => x0.ctrlKey,
      cF: x0 => x0.clientHeight,
      cG: o => Object.keys(o),
      cH: x0 => x0.readText(),
      cI: x0 => new Uint8Array(x0),
      cJ: () => globalThis.window.isSecureContext,
      cK: x0 => new window.ImageDecoder(x0),
      cL: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      cM: x0 => x0.vendor,
      cN: (x0,x1) => x0.key(x1),
      d: (o, p) => o[p],
      dB: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Uint32Array) return 1;
        return 2;
      },
      dC: x0 => x0.multiline,
      dD: s => s.trim(),
      dE: x0 => x0.getBoundingClientRect(),
      dF: x0 => x0.clientWidth,
      dG: x0 => x0.state,
      dH: x0 => x0.clipboard,
      dI: (x0,x1,x2) => x0.set(x1,x2),
      dJ: () => globalThis.crypto.subtle,
      dK: x0 => x0.name,
      dL: (x0,x1,x2) => x0.removeEventListener(x1,x2),
      dM: (o, p) => p in o,
      dN: x0 => x0.length,
      e: () => globalThis,
      eB: Function.prototype.call.bind(DataView.prototype.getInt32),
      eC: (string, token) => string.split(token),
      eD: x0 => x0.classList,
      eE: x0 => x0.y,
      eF: x0 => x0.isConnected,
      eG: x0 => x0.state,
      eH: (x0,x1) => x0.writeText(x1),
      eI: x0 => x0.buffer,
      eJ: (o, offsetInBytes, lengthInBytes) => {
        var dst = new ArrayBuffer(lengthInBytes);
        new Uint8Array(dst).set(new Uint8Array(o, offsetInBytes, lengthInBytes));
        return new DataView(dst);
      },
      eK: x0 => x0.repetitionCount,
      eL: (x0,x1) => x0.item(x1),
      eM: x0 => x0.groups,
      eN: (x0,x1,x2) => x0.setItem(x1,x2),
      f: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      fB: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Int32Array) return 1;
        return 2;
      },
      fC: o => o instanceof Array,
      fD: x0 => x0.relatedTarget,
      fE: x0 => x0.x,
      fF: x0 => x0.head,
      fG: (x0,x1) => x0.go(x1),
      fH: x0 => x0.unlock(),
      fI: x0 => x0.wasmMemory,
      fJ: (a, s, e) => a.slice(s, e),
      fK: x0 => x0.frameCount,
      fL: () => new FileReader(),
      fM: x0 => x0.now(),
      fN: (x0,x1) => x0.removeItem(x1),
      g: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      gB: o => o instanceof Uint16Array,
      gC: (a, i) => a[i],
      gD: x0 => x0.hasFocus(),
      gE: x0 => x0.top,
      gF: (x0,x1) => { x0.content = x1 },
      gG: x0 => x0.hash,
      gH: (x0,x1) => x0.lock(x1),
      gI: () => globalThis.window._flutter_skwasmInstance,
      gJ: (x0,x1,x2) => globalThis.crypto.subtle.sign(x0,x1,x2),
      gK: x0 => x0.selectedTrack,
      gL: (x0,x1) => x0.readAsArrayBuffer(x1),
      gM: x0 => x0.performance,
      gN: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      h: (x0,x1) => ({addView: x0,removeView: x1}),
      hB: Function.prototype.call.bind(DataView.prototype.getUint16),
      hC: a => a.length,
      hD: x0 => x0.shiftKey,
      hE: x0 => x0.left,
      hF: (x0,x1) => { x0.name = x1 },
      hG: x0 => x0.location,
      hH: x0 => x0.orientation,
      hI: x0 => x0.fontFallbackBaseUrl,
      hJ: (x0,x1) => ({name: x0,hash: x1}),
      hK: x0 => x0.completed,
      hL: x0 => x0.result,
      hM: () => globalThis.__neolabsBootStart,
      hN: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      i: (l, r) => l === r,
      iB: o => o instanceof Int16Array,
      iC: (x0,x1) => x0.test(x1),
      iD: x0 => x0.body,
      iE: x0 => x0.scrollTop,
      iF: (x0,x1) => x0.removeChild(x1),
      iG: x0 => x0.search,
      iH: (x0,x1) => x0.querySelector(x1),
      iI: (x0,x1,x2) => x0.slice(x1,x2),
      iJ: (x0,x1,x2,x3) => ({name: x0,hash: x1,salt: x2,info: x3}),
      iK: x0 => x0.ready,
      iL: x0 => x0.size,
      iM: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      iN: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      j: x0 => x0.random(),
      jB: Function.prototype.call.bind(DataView.prototype.getInt16),
      jC: x0 => x0.userAgent,
      jD: x0 => x0.visibilityState,
      jE: x0 => x0.offsetTop,
      jF: x0 => x0.firstChild,
      jG: x0 => x0.pathname,
      jH: (x0,x1) => { x0.title = x1 },
      jI: (x0,x1) => x0.decode(x1),
      jJ: (x0,x1,x2) => globalThis.crypto.subtle.deriveBits(x0,x1,x2),
      jK: x0 => x0.tracks,
      jL: x0 => x0.name,
      jM: (x0,x1) => { x0.returnValue = x1 },
      jN: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      k: o => o,
      kB: o => o instanceof Uint8ClampedArray,
      kC: x0 => x0.navigator,
      kD: (x0,x1,x2) => x0.removeEventListener(x1,x2),
      kE: x0 => x0.scrollLeft,
      kF: x0 => x0.viewConstraints,
      kG: (x0,x1) => x0.querySelectorAll(x1),
      kH: (x0,x1) => x0.vibrate(x1),
      kI: (x0,x1) => x0.adoptText(x1),
      kJ: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      kK: () => globalThis.window.ImageDecoder,
      kL: x0 => x0.type,
      kM: () => {
        // On browsers return `globalThis.location.href`
        if (globalThis.location != null) {
          return globalThis.location.href;
        }
        return null;
      },
      kN: (x0,x1) => { x0.ondragleave = x1 },
      l: o => {
        if (o === undefined || o === null) return 0;
        if (typeof o === 'number') return 1;
        return 2;
      },
      lB: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Uint8Array) return 1;
        return 2;
      },
      lC: Function.prototype.call.bind(String.prototype.toLowerCase),
      lD: (a, l) => a.length = l,
      lE: x0 => x0.offsetLeft,
      lF: x0 => x0.hostElement,
      lG: (d, digits) => d.toFixed(digits),
      lH: x0 => x0.arrayBuffer(),
      lI: x0 => x0.first(),
      lJ: (x0,x1,x2) => x0.addEventListener(x1,x2),
      lK: x0 => x0.allocateRenderId(),
      lL: (x0,x1,x2) => x0.slice(x1,x2),
      lM: x0 => x0.canvasKitMaximumSurfaces,
      lN: x0 => x0.clientY,
      m: () => globalThis.Math,
      mB: Function.prototype.call.bind(DataView.prototype.setInt32),
      mC: Object.is,
      mD: x0 => x0.disconnect(),
      mE: x0 => x0.offsetParent,
      mF: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      mG: x0 => x0.maxHeight,
      mH: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof ArrayBuffer) return 1;
        if (globalThis.SharedArrayBuffer !== undefined &&
            o instanceof SharedArrayBuffer) {
          return 2;
        }
        return 3;
      },
      mI: x0 => x0.next(),
      mJ: x0 => x0.preventDefault(),
      mK: (o, p) => delete o[p],
      mL: (o) => Array.isArray(o) || o instanceof Array,
      mM: x0 => x0.nextSibling,
      mN: x0 => x0.clientX,
      n: (x0,x1,x2,x3) => x0.addEventListener(x1,x2,x3),
      nB: Function.prototype.call.bind(DataView.prototype.setUint32),
      nC: x0 => x0.vendor,
      nD: x0 => new Intl.Locale(x0),
      nE: x0 => x0.offsetY,
      nF: x0 => ({runApp: x0}),
      nG: x0 => x0.maxWidth,
      nH: x0 => x0.status,
      nI: x0 => x0.current(),
      nJ: (x0,x1) => x0.querySelector(x1),
      nK: (x0,x1) => x0.createElement(x1),
      nL: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      nM: (x0,x1) => x0.debug(x1),
      nN: (x0,x1) => { x0.ondragover = x1 },
      o: b => !!b,
      oB: Function.prototype.call.bind(DataView.prototype.setInt16),
      oC: (x0,x1) => x0.createTextNode(x1),
      oD: x0 => x0.region,
      oE: x0 => x0.offsetX,
      oF: x0 => x0.close(),
      oG: x0 => x0.minHeight,
      oH: (x0,x1) => x0.fetch(x1),
      oI: (x0,x1) => new Intl.v8BreakIterator(x0,x1),
      oJ: (x0,x1) => x0.appendChild(x1),
      oK: (x0,x1) => x0.append(x1),
      oL: x0 => x0.length,
      oM: x0 => x0.hostElement,
      oN: (x0,x1) => { x0.ondragenter = x1 },
      p: () => globalThis.document,
      pB: Function.prototype.call.bind(DataView.prototype.setUint16),
      pC: (x0,x1) => { x0.id = x1 },
      pD: x0 => x0.script,
      pE: (o, p, r) => o.replace(p, () => r),
      pF: (handle) => clearInterval(handle),
      pG: x0 => x0.minWidth,
      pH: x0 => x0.content,
      pI: x0 => x0.v8BreakIterator,
      pJ: (x0,x1,x2,x3) => x0.removeEventListener(x1,x2,x3),
      pK: (x0,x1,x2) => x0.insertRule(x1,x2),
      pL: x0 => x0.files,
      pM: x0 => x0.location,
      pN: (x0,x1) => { x0.ondrop = x1 },
      q: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      qB: Function.prototype.call.bind(DataView.prototype.setUint8),
      qC: (x0,x1) => { x0.nonce = x1 },
      qD: x0 => x0.language,
      qE: (o, p, r) => o.replaceAll(p, () => r),
      qF: (map, o, v) => map.set(o, v),
      qG: (x0,x1) => x0.removeProperty(x1),
      qH: x0 => x0.document,
      qI: () => globalThis.Intl,
      qJ: x0 => x0.src,
      qK: (x0,x1) => x0.add(x1),
      qL: (x0,x1) => { x0.accept = x1 },
      qM: (x0,x1) => x0.getModifierState(x1),
      qN: x0 => x0.webkitGetAsEntry(),
      r: (x0,x1) => x0.focus(x1),
      rB: Function.prototype.call.bind(DataView.prototype.setInt8),
      rC: x0 => x0.nonce,
      rD: x0 => x0.languages,
      rE: x0 => x0.deltaMode,
      rF: () => new WeakMap(),
      rG: (x0,x1) => x0.add(x1),
      rH: x0 => new WeakRef(x0),
      rI: (x0,x1) => x0.segment(x1),
      rJ: (x0,x1,x2,x3) => x0.addEventListener(x1,x2,x3),
      rK: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      rL: (x0,x1) => { x0.multiple = x1 },
      rM: x0 => x0.metaKey,
      rN: x0 => x0.createReader(),
      s: () => ({}),
      sB: Function.prototype.call.bind(DataView.prototype.getInt8),
      sC: () => globalThis.window.flutterConfiguration,
      sD: (x0,x1) => x0.observe(x1),
      sE: x0 => x0.deltaY,
      sF: Function.prototype.call.bind(DataView.prototype.getBigInt64),
      sG: x0 => x0.data,
      sH: x0 => x0.deref(),
      sI: x0 => x0.index,
      sJ: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      sK: (x0,x1,x2) => x0.addEventListener(x1,x2),
      sL: (x0,x1) => { x0.draggable = x1 },
      sM: x0 => x0.altKey,
      sN: () => new Blob(),
      t: (o, p, v) => o[p] = v,
      tB: o => {
        if (o === null || o === undefined) return 0;
        if (o instanceof Int8Array) return 1;
        return 2;
      },
      tC: (x0,x1) => x0.attachShadow(x1),
      tD: (wasmFunction,f) => finalizeWrapper(f, function(x0,x1) { return wasmFunction(f,arguments.length,x0,x1) }),
      tE: x0 => x0.deltaX,
      tF: Function.prototype.call.bind(DataView.prototype.setBigInt64),
      tG: (x0,x1) => x0.removeAttribute(x1),
      tH: () => globalThis.WeakRef,
      tI: x0 => x0.next(),
      tJ: (x0,x1) => { x0.src = x1 },
      tK: x0 => x0.preventDefault(),
      tL: (x0,x1) => { x0.type = x1 },
      tM: x0 => x0.ctrlKey,
      tN: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      u: () => [],
      uB: (o, start, length) => new Float64Array(o.buffer, o.byteOffset + start, length),
      uC: (x0,x1) => x0.createElement(x1),
      uD: x0 => new ResizeObserver(x0),
      uE: x0 => x0.wheelDeltaY,
      uF: (o, start, length) => new BigInt64Array(o.buffer, o.byteOffset + start, length),
      uG: (x0,x1) => { x0.value = x1 },
      uH: (x0,x1) => x0.append(x1),
      uI: x0 => x0.value,
      uJ: x0 => x0.baseURI,
      uK: x0 => x0.createRange(),
      uL: x0 => x0.reload(),
      uM: x0 => x0.isComposing,
      uN: (x0,x1) => x0.file(x1),
      v: (a, i) => a.push(i),
      vB: (o, start, length) => new Float32Array(o.buffer, o.byteOffset + start, length),
      vC: x0 => x0.scale,
      vD: (x0,x1) => x0.getPropertyValue(x1),
      vE: x0 => x0.wheelDeltaX,
      vF: () => {
        return typeof process != "undefined" &&
               Object.prototype.toString.call(process) == "[object process]" &&
               process.platform == "win32"
      },
      vG: (x0,x1) => { x0.value = x1 },
      vH: x0 => x0.click(),
      vI: x0 => x0.done,
      vJ: (x0,x1) => { x0.async = x1 },
      vK: (x0,x1) => x0.selectNode(x1),
      vL: () => globalThis.Notification.requestPermission(),
      vM: x0 => x0.code,
      vN: x0 => x0.lastModified,
      w: x0 => new Int8Array(x0),
      wB: (o, start, length) => new Uint32Array(o.buffer, o.byteOffset + start, length),
      wC: x0 => x0.visualViewport,
      wD: x0 => globalThis.parseFloat(x0),
      wE: x0 => x0.bottom,
      wF: (jsArray, jsArrayOffset, wasmArray, wasmArrayOffset, length) => {
        const setValue = dartInstance.exports.$wasmF32ArraySet;
        for (let i = 0; i < length; i++) {
          setValue(wasmArray, wasmArrayOffset + i, jsArray[jsArrayOffset + i]);
        }
      },
      wG: x0 => x0.value,
      wH: x0 => x0.remove(),
      wI: (o, m, a) => o[m].apply(o, a),
      wJ: (x0,x1) => { x0.charset = x1 },
      wK: x0 => x0.getSelection(),
      wL: (x0,x1,x2,x3) => x0.putImageData(x1,x2,x3),
      wM: x0 => x0.repeat,
      wN: x0 => x0.fullPath,
      x: (jsArray, jsArrayOffset, wasmArray, wasmArrayOffset, length) => {
        const getValue = dartInstance.exports.$wasmI8ArrayGet;
        for (let i = 0; i < length; i++) {
          jsArray[jsArrayOffset + i] = getValue(wasmArray, wasmArrayOffset + i);
        }
      },
      xB: (o, start, length) => new Int32Array(o.buffer, o.byteOffset + start, length),
      xC: x0 => x0.devicePixelRatio,
      xD: (x0,x1) => x0.getComputedStyle(x1),
      xE: x0 => x0.right,
      xF: (jsArray, jsArrayOffset, wasmArray, wasmArrayOffset, length) => {
        const setValue = dartInstance.exports.$wasmF64ArraySet;
        for (let i = 0; i < length; i++) {
          setValue(wasmArray, wasmArrayOffset + i, jsArray[jsArrayOffset + i]);
        }
      },
      xG: x0 => x0.selectionDirection,
      xH: x0 => x0.body,
      xI: x0 => x0.iterator,
      xJ: (x0,x1) => { x0.type = x1 },
      xK: x0 => x0.removeAllRanges(),
      xL: x0 => x0.arrayBuffer(),
      xM: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      xN: x0 => x0.name,
      y: x0 => new Uint8Array(x0),
      yB: (o, start, length) => new Uint16Array(o.buffer, o.byteOffset + start, length),
      yC: x0 => x0.height,
      yD: x0 => x0.documentElement,
      yE: x0 => x0.clientY,
      yF: () => new AbortController(),
      yG: x0 => x0.selectionStart,
      yH: () => globalThis.document,
      yI: () => globalThis.Symbol,
      yJ: x0 => { globalThis.pdfiumWasmWorkerUrl = x0 },
      yK: (x0,x1) => x0.addRange(x1),
      yL: (x0,x1) => x0.transferFromImageBitmap(x1),
      yM: (x0,x1) => x0.removeAttribute(x1),
      yN: (wasmFunction,f) => finalizeWrapper(f, function(x0) { return wasmFunction(f,arguments.length,x0) }),
      z: x0 => new Uint8ClampedArray(x0),
      zB: (o, start, length) => new Int16Array(o.buffer, o.byteOffset + start, length),
      zC: x0 => x0.width,
      zD: x0 => x0.computedStyleMap(),
      zE: x0 => x0.clientX,
      zF: (x0,x1,x2,x3,x4,x5) => ({method: x0,headers: x1,body: x2,credentials: x3,redirect: x4,signal: x5}),
      zG: x0 => x0.selectionEnd,
      zH: (x0,x1) => { x0.display = x1 },
      zI: (x0,x1) => new Intl.Segmenter(x0,x1),
      zJ: x0 => ({type: x0}),
      zK: () => globalThis.window,
      zL: x0 => x0.rasterEndMilliseconds,
      zM: x0 => x0.load(),
      zN: (x0,x1) => x0.readEntries(x1),

    };

    const baseImports = {
      _: dart2wasm,
      Math: Math,
      Date: Date,
      Object: Object,
      Array: Array,
      Reflect: Reflect,
      WebAssembly: {
        JSTag: WebAssembly.JSTag,
      },
      "": new Proxy({}, { get(_, prop) { return prop; } }),

    };

    

    dartInstance = await WebAssembly.instantiate(this.module, {
      ...baseImports,
      ...additionalImports,
      
    });

    return new InstantiatedApp(this, dartInstance);
  }
}

class InstantiatedApp {
  constructor(compiledApp, instantiatedModule) {
    this.compiledApp = compiledApp;
    this.instantiatedModule = instantiatedModule;
  }

  // Call the main function with the given arguments.
  invokeMain(...args) {
    this.instantiatedModule.exports.$invokeMain(args);
  }
}
