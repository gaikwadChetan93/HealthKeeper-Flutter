# Original report viewer credits

## report.bundle.js

- PDF.js (pdfjs-dist 6.5.438): Copyright Mozilla Foundation and contributors, Apache License 2.0.
  Licence text: assets/licenses/pdfjs.txt, and the app's licences page.

The viewer shows the report the server keeps for the person. The file is passed to the page in
memory, is never written to the device, and the page has no network access (its Content
Security Policy blocks every connection).
