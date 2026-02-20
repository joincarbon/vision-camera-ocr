/* eslint-disable no-undef */
import { VisionCameraProxy, Frame } from 'react-native-vision-camera';

type BoundingFrame = {
  x: number;
  y: number;
  width: number;
  height: number;
  boundingCenterX: number;
  boundingCenterY: number;
};

type BoundingBox = {
  top: number;
  right: number;
  bottom: number;
  left: number;
};

type Point = { x: number; y: number };

type Symbol = {
  text: string;
  cornerPoints?: Point[];
  frame?: BoundingFrame;
  boundingBox?: BoundingBox;
};

type TextElement = {
  text: string;
  frame?: BoundingFrame;
  boundingBox?: BoundingBox;
  cornerPoints?: Point[];
  symbols?: Symbol[];
};

type TextLine = {
  text: string;
  elements: TextElement[];
  frame?: BoundingFrame;
  boundingBox?: BoundingBox;
  recognizedLanguages: string[];
  cornerPoints?: Point[];
};

type TextBlock = {
  text: string;
  lines: TextLine[];
  frame?: BoundingFrame;
  boundingBox?: BoundingBox;
  recognizedLanguages: string[];
  cornerPoints?: Point[];
};

type Text = {
  text: string;
  blocks: TextBlock[];
};

export interface CropRegion{
  left: number;
  top: number;
  width: number;
  height: number;
}

export interface ScanOCRParams {
  cropRegion?: CropRegion;
  enableTextSmoothing?: boolean;
}

export type OCRFrame = {
  result: Text;
};

/**
 * Scans OCR.
 */
const plugin = VisionCameraProxy.initFrameProcessorPlugin('scanOCR');

export function scanOCR(frame: Frame, params?: ScanOCRParams): OCRFrame {
  'worklet';
  if (plugin == null) {
    throw new Error(
      'Failed to load Frame Processor Plugin "scanOCR"! Please check your dependencies and make sure that the plugin is linked correctly.'
    );
  }
  if (params) {
    return plugin.call(frame, params) as any;
  } else {
    return plugin.call(frame) as any;
  }
}
