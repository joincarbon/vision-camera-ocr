import Foundation
import Vision
import AVFoundation
import MLKitVision
import MLKitTextRecognition
import CoreImage
import UIKit

@objc(OCRFrameProcessorPlugin)
public class OCRFrameProcessorPlugin: FrameProcessorPlugin {
    
    private var textRecognizer = TextRecognizer()
    private static let latinOptions = TextRecognizerOptions()
    private var data: [String: Any] = [:]
    
    public override init(proxy: VisionCameraProxyHolder, options: [AnyHashable: Any]! = [:]) {
        super.init(proxy: proxy, options: options)
        self.textRecognizer = TextRecognizer.textRecognizer(options: OCRFrameProcessorPlugin.latinOptions)
    }
    
    static func processBlocks(blocks:[TextBlock]) -> Array<Any> {
            var blocksArray : [Any] = []
            for block in blocks {
                var blockData : [String:Any] = [:]
                blockData["blockText"] = block.text
                blockData["text"] = block.text
                blockData["frame"] = getFrame(rect: block.frame)
                blockData["boundingBox"] = getBoundingBox(rect: block.frame)
                blockData["lines"] = processLines(lines: block.lines)
                blocksArray.append(blockData)
            }
            return blocksArray
        }

        private static func processLines(lines:[TextLine]) -> Array<Any> {
            var linesArray : [Any] = []
            for line in lines {
                var lineData : [String:Any] = [:]
                lineData["text"] = line.text
                lineData["frame"] = getFrame(rect: line.frame)
                lineData["boundingBox"] = getBoundingBox(rect: line.frame)
                // Emit per-element bounding boxes so consumers can reconstruct
                // rows for spatially-split layouts (e.g. two-column nutrition
                // labels). Without these, the label column and value column read
                // as separate lines and cannot be paired. Mirrors the Android plugin.
                lineData["elements"] = processElements(elements: line.elements)
                linesArray.append(lineData)
            }
            return linesArray
        }

        private static func processElements(elements:[TextElement]) -> Array<Any> {
            var elementsArray : [Any] = []
            for element in elements {
                var elementData : [String:Any] = [:]
                elementData["text"] = element.text
                elementData["frame"] = getFrame(rect: element.frame)
                elementData["boundingBox"] = getBoundingBox(rect: element.frame)
                elementsArray.append(elementData)
            }
            return elementsArray
        }

        // ML Kit returns CGRect frames in the upright (orientation-corrected)
        // image space — top-left origin, the SAME coordinate system as the
        // Android plugin. Map them to the { top, left, right, bottom } shape the
        // JS reconstruction expects.
        private static func getBoundingBox(rect: CGRect) -> [String: Any] {
            return [
                "left": rect.origin.x,
                "top": rect.origin.y,
                "right": rect.origin.x + rect.size.width,
                "bottom": rect.origin.y + rect.size.height,
            ]
        }

        private static func getFrame(rect: CGRect) -> [String: Any] {
            return [
                "x": rect.midX,
                "y": rect.midY,
                "width": rect.size.width,
                "height": rect.size.height,
                "boundingCenterX": rect.midX,
                "boundingCenterY": rect.midY,
            ]
        }

    
    private func getOrientation(orientation: UIImage.Orientation) -> UIImage.Orientation {
        switch orientation {
            case .up:
              return .up
            case .left:
              return .right
            case .down:
              return .down
            case .right:
              return .left
            default:
              return .up
        }
    }
    
    public override func callback(_ frame: Frame, withArguments arguments: [AnyHashable: Any]?) -> Any? {
        
        let buffer = frame.buffer
        let image = VisionImage(buffer: buffer)
        image.orientation = getOrientation(orientation: frame.orientation)
        
        do {
            let result = try self.textRecognizer.results(in: image)
            let blocks = OCRFrameProcessorPlugin.processBlocks(blocks: result.blocks)

            if result.text.isEmpty {
                return [:]
            }else{
                return [
                    "result": [
                        "text": result.text,
                        "blocks": blocks,
                    ]
                ]
            }
        } catch {
            print("Failed to recognize text: \(error.localizedDescription).")
            return [:]
        }
    }
}
