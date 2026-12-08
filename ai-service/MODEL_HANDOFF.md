# Curovia OCR model handoff

Qwen2.5-VL-3B with the supplied PEFT adapter is the service OCR engine.
Images and scanned PDF pages use Qwen. PDFs with usable embedded text keep
their text layer. Machine-generated results are always sent to manual review.
Backend endpoints and the frontend upload/confirmation workflow are unchanged.

* Adapter: `models/curovia-handoff/qwen-adapter`
* Base: `models/curovia-handoff/qwen-base`
* To prepare the adapter again: `python qwen\_ocr.py qwen`
* To test: `python qwen\_ocr.py qwen --image PATH`
* To start: `python -m uvicorn main:app --host 127.0.0.1 --port 8000`

The service loads local safetensors only. It never downloads weights during an
upload. The regular setup requires about 9 GiB available RAM. The experimental
`CUROVIA\_QWEN\_DISK\_MMAP=1` option lowers the startup threshold to 5 GiB,
but inference can still use much more RAM. If the model is unavailable, the
OCR endpoint returns HTTP 503.
The upload endpoint scans the supplied bytes directly and stores extracted
results after a successful request. It does not retain a copy of new images.
If the scanner returns 503, the upload screen reports the failure.

For offline testing of 4-bit CPU loading, install `bitsandbytes` and set
`$env:CUROVIA\_QWEN\_INT4 = '1'` before running the CLI. This path is
experimental and uses the same original base and adapter files. Set the same
variable before starting Uvicorn to enable 4-bit OCR on this laptop. This mode
was verified on a synthetic single-word image. Full prescription accuracy and
latency have not been validated.

The handoff training report marks the independent Qwen test evaluation pending.
TrOCR remains an optional offline crop experiment, available with
`python qwen\_ocr.py trocr --image PATH`. The archived handwriting crop
preparation script is separate from the service and still needs its legacy
detector if run independently.



\## Current Repository Limitations



\- TrOCR model weights are included through Git LFS.

\- ORUS models and prescription region detector are included.

\- Qwen base model and trained adapter are not included.

\- Image OCR requires the missing Qwen model resources.

\- Local handwriting datasets and annotation files are excluded.

\- Full end-to-end OCR functionality has not been verified for this repository snapshot.

