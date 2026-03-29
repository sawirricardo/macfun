import AppKit
import QuartzCore

class OverlayWindow: NSWindow {
    init(screen: NSScreen) {
        super.init(
            contentRect: screen.frame,
            styleMask: .borderless,
            backing: .buffered,
            defer: false
        )

        self.level = .screenSaver
        self.backgroundColor = .clear
        self.isOpaque = false
        self.hasShadow = false
        self.ignoresMouseEvents = true
        self.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]

        let view = NSView(frame: NSRect(origin: .zero, size: screen.frame.size))
        view.wantsLayer = true
        view.layer?.backgroundColor = NSColor.clear.cgColor
        self.contentView = view
    }

    func show(effect: FunEffect) {
        orderFrontRegardless()

        guard let contentView = self.contentView, let layer = contentView.layer else { return }

        let b = contentView.bounds
        switch effect {
        case .confetti:     playConfetti(on: layer, in: b)
        case .rain:         playRain(on: layer, in: b)
        case .thunder:      playThunder(on: layer, in: b)
        case .earthquake:   playEarthquake(on: layer, in: b, duration: effect.duration)
        case .blushing:     playBlushing(on: layer, in: b, duration: effect.duration)
        case .snow:         playSnow(on: layer, in: b)
        case .aurora:       playAurora(on: layer, in: b, duration: effect.duration)
        case .sakura:       playSakura(on: layer, in: b)
        case .fireworks:    playFireworks(on: layer, in: b, duration: effect.duration)
        case .applause:     playApplause(on: layer, in: b, duration: effect.duration)
        case .levelUp:      playLevelUp(on: layer, in: b, duration: effect.duration)
        case .matrix:       playMatrix(on: layer, in: b, duration: effect.duration)
        case .disco:        playDisco(on: layer, in: b, duration: effect.duration)
        case .hearts:       playHearts(on: layer, in: b)
        case .rage:         playRage(on: layer, in: b, duration: effect.duration)
        case .bubbles:      playBubbles(on: layer, in: b)
        case .sparkle:      playSparkle(on: layer, in: b, duration: effect.duration)
        case .glitch:       playGlitch(on: layer, in: b, duration: effect.duration)
        case .glassBreaking: playGlassBreaking(on: layer, in: b, duration: effect.duration)
        }
    }

    func dismiss() {
        contentView?.layer?.sublayers?.forEach { $0.removeFromSuperlayer() }
        contentView?.layer?.removeAllAnimations()
        orderOut(nil)
    }

    // MARK: - Image Helpers

    private func makeCGImage(size: CGSize, draw: (CGContext) -> Void) -> CGImage? {
        let colorSpace = CGColorSpaceCreateDeviceRGB()
        guard let ctx = CGContext(
            data: nil,
            width: Int(size.width),
            height: Int(size.height),
            bitsPerComponent: 8,
            bytesPerRow: 0,
            space: colorSpace,
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else { return nil }
        draw(ctx)
        return ctx.makeImage()
    }

    // MARK: - Confetti

    private func playConfetti(on layer: CALayer, in bounds: CGRect) {
        let emitter = CAEmitterLayer()
        emitter.emitterPosition = CGPoint(x: bounds.midX, y: bounds.maxY + 10)
        emitter.emitterSize = CGSize(width: bounds.width, height: 1)
        emitter.emitterShape = .line
        emitter.renderMode = .oldestLast

        let colors: [(CGFloat, CGFloat, CGFloat)] = [
            (1.0, 0.2, 0.2),   // red
            (0.2, 0.5, 1.0),   // blue
            (0.2, 0.9, 0.3),   // green
            (1.0, 0.85, 0.1),  // yellow
            (1.0, 0.4, 0.7),   // pink
            (1.0, 0.6, 0.1),   // orange
            (0.7, 0.3, 1.0),   // purple
        ]

        var cells: [CAEmitterCell] = []
        for (r, g, b) in colors {
            // Circle confetti
            let circle = CAEmitterCell()
            circle.birthRate = 8
            circle.lifetime = 5.0
            circle.velocity = 250
            circle.velocityRange = 80
            circle.emissionLongitude = -CGFloat.pi / 2
            circle.emissionRange = .pi / 5
            circle.spin = 3
            circle.spinRange = 6
            circle.scale = 1.0
            circle.scaleRange = 0.3
            circle.alphaSpeed = -0.25
            circle.yAcceleration = -140
            circle.contents = makeCGImage(size: CGSize(width: 12, height: 12)) { ctx in
                ctx.setFillColor(CGColor(red: r, green: g, blue: b, alpha: 1.0))
                ctx.fillEllipse(in: CGRect(x: 0, y: 0, width: 12, height: 12))
            }
            cells.append(circle)

            // Rectangle confetti
            let rect = CAEmitterCell()
            rect.birthRate = 6
            rect.lifetime = 5.0
            rect.velocity = 220
            rect.velocityRange = 100
            rect.emissionLongitude = -CGFloat.pi / 2
            rect.emissionRange = .pi / 4
            rect.spin = 5
            rect.spinRange = 10
            rect.scale = 1.0
            rect.scaleRange = 0.4
            rect.alphaSpeed = -0.25
            rect.yAcceleration = -120
            rect.contents = makeCGImage(size: CGSize(width: 8, height: 14)) { ctx in
                ctx.setFillColor(CGColor(red: r, green: g, blue: b, alpha: 1.0))
                ctx.fill(CGRect(x: 0, y: 0, width: 8, height: 14))
            }
            cells.append(rect)
        }

        emitter.emitterCells = cells
        layer.addSublayer(emitter)

        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            emitter.birthRate = 0
        }
    }

    // MARK: - Rain

    private func playRain(on layer: CALayer, in bounds: CGRect) {
        // Blue tint overlay first (behind rain)
        let tintLayer = CALayer()
        tintLayer.frame = bounds
        tintLayer.backgroundColor = NSColor(calibratedRed: 0.05, green: 0.1, blue: 0.25, alpha: 0.0).cgColor
        layer.addSublayer(tintLayer)

        let fadeIn = CABasicAnimation(keyPath: "backgroundColor")
        fadeIn.fromValue = NSColor(calibratedRed: 0.05, green: 0.1, blue: 0.25, alpha: 0.0).cgColor
        fadeIn.toValue = NSColor(calibratedRed: 0.05, green: 0.1, blue: 0.25, alpha: 0.2).cgColor
        fadeIn.duration = 0.8
        fadeIn.fillMode = .forwards
        fadeIn.isRemovedOnCompletion = false
        tintLayer.add(fadeIn, forKey: "fadeIn")

        // Rain emitter
        let emitter = CAEmitterLayer()
        emitter.emitterPosition = CGPoint(x: bounds.midX, y: bounds.maxY + 50)
        emitter.emitterSize = CGSize(width: bounds.width * 1.5, height: 1)
        emitter.emitterShape = .line
        emitter.renderMode = .oldestLast

        let dropImage = makeCGImage(size: CGSize(width: 3, height: 24)) { ctx in
            let colors = [
                CGColor(red: 0.6, green: 0.75, blue: 1.0, alpha: 0.9),
                CGColor(red: 0.5, green: 0.7, blue: 1.0, alpha: 0.3),
            ]
            let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(),
                                      colors: colors as CFArray, locations: [0, 1])!
            ctx.drawLinearGradient(gradient,
                                  start: CGPoint(x: 1.5, y: 24),
                                  end: CGPoint(x: 1.5, y: 0),
                                  options: [])
        }

        let raindrop = CAEmitterCell()
        raindrop.birthRate = 200
        raindrop.lifetime = 2.2
        raindrop.velocity = 600
        raindrop.velocityRange = 150
        raindrop.emissionLongitude = -CGFloat.pi / 2 - 0.12
        raindrop.emissionRange = 0.05
        raindrop.scale = 1.0
        raindrop.scaleRange = 0.3
        raindrop.alphaSpeed = -0.3
        raindrop.xAcceleration = -30
        raindrop.yAcceleration = -120
        raindrop.contents = dropImage

        emitter.emitterCells = [raindrop]
        layer.addSublayer(emitter)

        DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
            emitter.birthRate = 0
        }
    }

    // MARK: - Thunder

    private func playThunder(on layer: CALayer, in bounds: CGRect) {
        let flashLayer = CALayer()
        flashLayer.frame = bounds
        flashLayer.backgroundColor = NSColor.white.cgColor
        flashLayer.opacity = 0
        layer.addSublayer(flashLayer)

        // Flash sequence: quick flashes like real lightning
        let flashSequence: [(delay: Double, opacity: Float, duration: Double)] = [
            (0.0, 0.7, 0.06),
            (0.06, 0.0, 0.08),
            (0.2, 0.9, 0.08),
            (0.28, 0.0, 0.15),
            (0.6, 0.5, 0.05),
            (0.65, 0.0, 0.1),
            (1.0, 0.8, 0.07),
            (1.07, 0.0, 0.4),
        ]

        for flash in flashSequence {
            DispatchQueue.main.asyncAfter(deadline: .now() + flash.delay) {
                let anim = CABasicAnimation(keyPath: "opacity")
                anim.fromValue = flash.opacity
                anim.toValue = 0.0
                anim.duration = flash.duration
                anim.fillMode = .forwards
                anim.isRemovedOnCompletion = false
                flashLayer.add(anim, forKey: "flash_\(flash.delay)")
            }
        }

        // Draw lightning bolt at first big flash
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            self.addLightningBolt(to: layer, in: bounds)
        }
        // Second bolt
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            self.addLightningBolt(to: layer, in: bounds)
        }
    }

    private func addLightningBolt(to layer: CALayer, in bounds: CGRect) {
        let boltLayer = CAShapeLayer()
        boltLayer.frame = bounds

        let path = CGMutablePath()
        let startX = bounds.midX + CGFloat.random(in: -200...200)
        var y = bounds.maxY
        var x = startX

        path.move(to: CGPoint(x: x, y: y))
        while y > bounds.height * 0.3 {
            y -= CGFloat.random(in: 40...90)
            x += CGFloat.random(in: -50...50)
            path.addLine(to: CGPoint(x: x, y: y))

            // Occasional branch
            if Bool.random() && Bool.random() {
                let branchPath = CGMutablePath()
                branchPath.move(to: CGPoint(x: x, y: y))
                var bx = x, by = y
                for _ in 0..<3 {
                    by -= CGFloat.random(in: 15...35)
                    bx += CGFloat.random(in: -30...30)
                    branchPath.addLine(to: CGPoint(x: bx, y: by))
                }
                let branchLayer = CAShapeLayer()
                branchLayer.path = branchPath
                branchLayer.strokeColor = NSColor(white: 1.0, alpha: 0.6).cgColor
                branchLayer.lineWidth = 1.5
                branchLayer.fillColor = nil
                layer.addSublayer(branchLayer)

                let branchFade = CABasicAnimation(keyPath: "opacity")
                branchFade.fromValue = 1.0
                branchFade.toValue = 0.0
                branchFade.duration = 0.3
                branchFade.beginTime = CACurrentMediaTime() + 0.1
                branchFade.fillMode = .forwards
                branchFade.isRemovedOnCompletion = false
                branchLayer.add(branchFade, forKey: "fade")
            }
        }

        boltLayer.path = path
        boltLayer.strokeColor = NSColor.white.cgColor
        boltLayer.lineWidth = 3
        boltLayer.fillColor = nil
        boltLayer.lineCap = .round
        boltLayer.lineJoin = .round
        boltLayer.shadowColor = NSColor(calibratedRed: 0.6, green: 0.7, blue: 1.0, alpha: 1.0).cgColor
        boltLayer.shadowRadius = 20
        boltLayer.shadowOpacity = 1
        boltLayer.shadowOffset = .zero
        layer.addSublayer(boltLayer)

        let fadeOut = CABasicAnimation(keyPath: "opacity")
        fadeOut.fromValue = 1.0
        fadeOut.toValue = 0.0
        fadeOut.duration = 0.4
        fadeOut.beginTime = CACurrentMediaTime() + 0.15
        fadeOut.fillMode = .forwards
        fadeOut.isRemovedOnCompletion = false
        boltLayer.add(fadeOut, forKey: "boltFade")
    }

    // MARK: - Earthquake

    private func playEarthquake(on layer: CALayer, in bounds: CGRect, duration: TimeInterval) {
        let effectLayer = CALayer()
        effectLayer.frame = bounds
        layer.addSublayer(effectLayer)

        let tintLayer = CALayer()
        tintLayer.frame = bounds
        tintLayer.backgroundColor = NSColor(calibratedRed: 0.3, green: 0.15, blue: 0.05, alpha: 0.2).cgColor
        effectLayer.addSublayer(tintLayer)

        let crackLayer = makeEarthquakeCrackLayer(in: bounds)
        effectLayer.addSublayer(crackLayer)

        // Dust particles rising from bottom
        let emitter = CAEmitterLayer()
        emitter.emitterPosition = CGPoint(x: bounds.midX, y: 0)
        emitter.emitterSize = CGSize(width: bounds.width, height: 1)
        emitter.emitterShape = .line
        emitter.renderMode = .oldestLast

        let dust = CAEmitterCell()
        dust.birthRate = 60
        dust.lifetime = 2.0
        dust.velocity = 80
        dust.velocityRange = 40
        dust.emissionLongitude = .pi / 2  // Upward
        dust.emissionRange = .pi / 3
        dust.scale = 1.0
        dust.scaleRange = 0.5
        dust.alphaSpeed = -0.5
        dust.yAcceleration = -30
        dust.contents = makeCGImage(size: CGSize(width: 6, height: 6)) { ctx in
            ctx.setFillColor(CGColor(red: 0.5, green: 0.4, blue: 0.3, alpha: 0.6))
            ctx.fillEllipse(in: CGRect(x: 0, y: 0, width: 6, height: 6))
        }
        emitter.emitterCells = [dust]
        effectLayer.addSublayer(emitter)

        addEarthquakeShake(to: effectLayer, duration: duration)

        DispatchQueue.main.asyncAfter(deadline: .now() + duration) {
            emitter.birthRate = 0
        }

        // Fade out tint at end
        let fadeOut = CABasicAnimation(keyPath: "opacity")
        fadeOut.fromValue = 1.0
        fadeOut.toValue = 0.0
        fadeOut.duration = 0.3
        fadeOut.beginTime = CACurrentMediaTime() + duration - 0.3
        fadeOut.fillMode = .forwards
        fadeOut.isRemovedOnCompletion = false
        tintLayer.add(fadeOut, forKey: "tintFade")
        crackLayer.add(fadeOut, forKey: "crackFade")
    }

    private func makeEarthquakeCrackLayer(in bounds: CGRect) -> CAShapeLayer {
        let crackLayer = CAShapeLayer()
        crackLayer.frame = bounds
        crackLayer.strokeColor = NSColor(calibratedWhite: 0.18, alpha: 0.85).cgColor
        crackLayer.fillColor = nil
        crackLayer.lineWidth = 3
        crackLayer.lineCap = .round
        crackLayer.lineJoin = .round

        let path = CGMutablePath()
        let crackCount = 3

        for index in 0..<crackCount {
            let startX = bounds.width * (0.2 + CGFloat(index) * 0.25)
            var point = CGPoint(x: startX, y: bounds.maxY)
            path.move(to: point)

            while point.y > bounds.height * 0.15 {
                point = CGPoint(
                    x: point.x + CGFloat.random(in: -40...40),
                    y: point.y - CGFloat.random(in: 50...110)
                )
                path.addLine(to: point)
            }
        }

        crackLayer.path = path
        return crackLayer
    }

    private func addEarthquakeShake(to layer: CALayer, duration: TimeInterval) {
        let xShake = CAKeyframeAnimation(keyPath: "transform.translation.x")
        xShake.values = [0, -16, 14, -13, 11, -8, 6, -4, 2, 0]
        xShake.keyTimes = [0, 0.08, 0.18, 0.3, 0.42, 0.56, 0.7, 0.82, 0.92, 1]
        xShake.duration = duration
        xShake.isAdditive = true
        xShake.timingFunction = CAMediaTimingFunction(name: .linear)

        let yShake = CAKeyframeAnimation(keyPath: "transform.translation.y")
        yShake.values = [0, 8, -10, 7, -6, 4, -3, 2, -1, 0]
        yShake.keyTimes = xShake.keyTimes
        yShake.duration = duration
        yShake.isAdditive = true
        yShake.timingFunction = CAMediaTimingFunction(name: .linear)

        layer.add(xShake, forKey: "earthquake-shake-x")
        layer.add(yShake, forKey: "earthquake-shake-y")
    }

    // MARK: - Blushing

    private func playBlushing(on layer: CALayer, in bounds: CGRect, duration: TimeInterval) {
        let cheekSize: CGFloat = min(bounds.width, bounds.height) * 0.15
        let cheekY = bounds.midY - cheekSize * 0.5
        let spacing = bounds.width * 0.15

        let leftCheek = makeBlushLayer(
            center: CGPoint(x: bounds.midX - spacing, y: cheekY),
            size: cheekSize
        )
        let rightCheek = makeBlushLayer(
            center: CGPoint(x: bounds.midX + spacing, y: cheekY),
            size: cheekSize
        )

        layer.addSublayer(leftCheek)
        layer.addSublayer(rightCheek)

        // Overall pink tint
        let tintLayer = CALayer()
        tintLayer.frame = bounds
        tintLayer.backgroundColor = NSColor(calibratedRed: 1.0, green: 0.4, blue: 0.5, alpha: 0.0).cgColor
        layer.insertSublayer(tintLayer, at: 0)

        let tintIn = CABasicAnimation(keyPath: "backgroundColor")
        tintIn.fromValue = NSColor(calibratedRed: 1.0, green: 0.4, blue: 0.5, alpha: 0.0).cgColor
        tintIn.toValue = NSColor(calibratedRed: 1.0, green: 0.4, blue: 0.5, alpha: 0.08).cgColor
        tintIn.duration = duration * 0.3
        tintIn.autoreverses = true
        tintIn.fillMode = .forwards
        tintIn.isRemovedOnCompletion = false
        tintLayer.add(tintIn, forKey: "tint")

        for cheek in [leftCheek, rightCheek] {
            let fadeIn = CAKeyframeAnimation(keyPath: "opacity")
            fadeIn.values = [0.0, 0.6, 0.5, 0.6, 0.5, 0.0]
            fadeIn.keyTimes = [0, 0.2, 0.4, 0.6, 0.8, 1.0]
            fadeIn.duration = duration
            fadeIn.fillMode = .forwards
            fadeIn.isRemovedOnCompletion = false
            cheek.add(fadeIn, forKey: "blush")

            let scale = CAKeyframeAnimation(keyPath: "transform.scale")
            scale.values = [0.8, 1.1, 1.0, 1.1, 1.0, 0.8]
            scale.keyTimes = [0, 0.2, 0.4, 0.6, 0.8, 1.0]
            scale.duration = duration
            scale.fillMode = .forwards
            scale.isRemovedOnCompletion = false
            cheek.add(scale, forKey: "pulse")
        }
    }

    private func makeBlushLayer(center: CGPoint, size: CGFloat) -> CALayer {
        let layer = CAGradientLayer()
        layer.type = .radial
        layer.frame = CGRect(x: center.x - size, y: center.y - size, width: size * 2, height: size * 2)
        layer.colors = [
            NSColor(calibratedRed: 1.0, green: 0.3, blue: 0.4, alpha: 0.5).cgColor,
            NSColor(calibratedRed: 1.0, green: 0.4, blue: 0.5, alpha: 0.0).cgColor,
        ]
        layer.startPoint = CGPoint(x: 0.5, y: 0.5)
        layer.endPoint = CGPoint(x: 1.0, y: 1.0)
        layer.cornerRadius = size
        layer.opacity = 0
        return layer
    }

    // MARK: - Snow

    private func playSnow(on layer: CALayer, in bounds: CGRect) {
        let emitter = CAEmitterLayer()
        emitter.emitterPosition = CGPoint(x: bounds.midX, y: bounds.maxY + 10)
        emitter.emitterSize = CGSize(width: bounds.width * 1.2, height: 1)
        emitter.emitterShape = .line
        emitter.renderMode = .oldestLast

        let snowflakeImage = makeCGImage(size: CGSize(width: 10, height: 10)) { ctx in
            ctx.setFillColor(CGColor(red: 1, green: 1, blue: 1, alpha: 0.9))
            ctx.fillEllipse(in: CGRect(x: 0, y: 0, width: 10, height: 10))
        }

        // Small flakes
        let small = CAEmitterCell()
        small.birthRate = 30
        small.lifetime = 8.0
        small.velocity = 30
        small.velocityRange = 20
        small.emissionLongitude = -CGFloat.pi / 2
        small.emissionRange = .pi / 6
        small.spin = 1
        small.spinRange = 3
        small.scale = 0.5
        small.scaleRange = 0.3
        small.alphaSpeed = -0.08
        small.xAcceleration = 5
        small.yAcceleration = -10
        small.contents = snowflakeImage

        // Large flakes
        let large = CAEmitterCell()
        large.birthRate = 10
        large.lifetime = 10.0
        large.velocity = 20
        large.velocityRange = 15
        large.emissionLongitude = -CGFloat.pi / 2
        large.emissionRange = .pi / 8
        large.spin = 0.5
        large.spinRange = 2
        large.scale = 1.2
        large.scaleRange = 0.4
        large.alphaSpeed = -0.06
        large.xAcceleration = 8
        large.yAcceleration = -8
        large.contents = snowflakeImage

        emitter.emitterCells = [small, large]
        layer.addSublayer(emitter)

        DispatchQueue.main.asyncAfter(deadline: .now() + 3.5) {
            emitter.birthRate = 0
        }
    }

    // MARK: - Aurora

    private func playAurora(on layer: CALayer, in bounds: CGRect, duration: TimeInterval) {
        let auroraColors: [(r: CGFloat, g: CGFloat, b: CGFloat)] = [
            (0.1, 0.9, 0.5),   // green
            (0.2, 0.6, 1.0),   // blue
            (0.5, 0.2, 0.9),   // purple
            (0.1, 0.8, 0.7),   // teal
        ]

        for (i, color) in auroraColors.enumerated() {
            let band = CAGradientLayer()
            let bandHeight = bounds.height * 0.35
            let yOffset = bounds.maxY - bandHeight - CGFloat(i) * bounds.height * 0.08
            band.frame = CGRect(x: -bounds.width * 0.1, y: yOffset, width: bounds.width * 1.2, height: bandHeight)
            band.colors = [
                CGColor(red: color.r, green: color.g, blue: color.b, alpha: 0.0),
                CGColor(red: color.r, green: color.g, blue: color.b, alpha: 0.15),
                CGColor(red: color.r, green: color.g, blue: color.b, alpha: 0.08),
                CGColor(red: color.r, green: color.g, blue: color.b, alpha: 0.0),
            ]
            band.startPoint = CGPoint(x: 0, y: 0)
            band.endPoint = CGPoint(x: 0, y: 1)
            band.opacity = 0
            layer.addSublayer(band)

            // Fade in
            let fadeIn = CABasicAnimation(keyPath: "opacity")
            fadeIn.fromValue = 0
            fadeIn.toValue = 1
            fadeIn.duration = 1.0
            fadeIn.beginTime = CACurrentMediaTime() + Double(i) * 0.3
            fadeIn.fillMode = .forwards
            fadeIn.isRemovedOnCompletion = false
            band.add(fadeIn, forKey: "fadeIn")

            // Shimmer / horizontal wave
            let wave = CAKeyframeAnimation(keyPath: "transform.translation.x")
            let amplitude = 40.0 + Double(i) * 15.0
            wave.values = [0, amplitude, -amplitude * 0.7, amplitude * 0.5, 0]
            wave.keyTimes = [0, 0.25, 0.5, 0.75, 1]
            wave.duration = 3.0 + Double(i) * 0.5
            wave.repeatCount = .infinity
            wave.autoreverses = true
            wave.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
            band.add(wave, forKey: "wave")

            // Fade out at end
            let fadeOut = CABasicAnimation(keyPath: "opacity")
            fadeOut.fromValue = 1
            fadeOut.toValue = 0
            fadeOut.duration = 0.8
            fadeOut.beginTime = CACurrentMediaTime() + duration - 1.0
            fadeOut.fillMode = .forwards
            fadeOut.isRemovedOnCompletion = false
            band.add(fadeOut, forKey: "fadeOut")
        }
    }

    // MARK: - Sakura

    private func playSakura(on layer: CALayer, in bounds: CGRect) {
        let emitter = CAEmitterLayer()
        emitter.emitterPosition = CGPoint(x: bounds.maxX + 20, y: bounds.maxY * 0.7)
        emitter.emitterSize = CGSize(width: 1, height: bounds.height * 0.8)
        emitter.emitterShape = .line
        emitter.renderMode = .oldestLast

        let petalImage = makeCGImage(size: CGSize(width: 14, height: 10)) { ctx in
            ctx.setFillColor(CGColor(red: 1.0, green: 0.7, blue: 0.8, alpha: 0.9))
            ctx.fillEllipse(in: CGRect(x: 0, y: 1, width: 14, height: 8))
            ctx.setFillColor(CGColor(red: 1.0, green: 0.8, blue: 0.85, alpha: 0.7))
            ctx.fillEllipse(in: CGRect(x: 3, y: 0, width: 8, height: 10))
        }

        let petal = CAEmitterCell()
        petal.birthRate = 25
        petal.lifetime = 7.0
        petal.velocity = 60
        petal.velocityRange = 30
        petal.emissionLongitude = .pi  // Left
        petal.emissionRange = .pi / 4
        petal.spin = 1.5
        petal.spinRange = 4
        petal.scale = 1.0
        petal.scaleRange = 0.5
        petal.alphaSpeed = -0.1
        petal.xAcceleration = -15
        petal.yAcceleration = -25
        petal.contents = petalImage

        // Tiny petal variant
        let tiny = CAEmitterCell()
        tiny.birthRate = 15
        tiny.lifetime = 6.0
        tiny.velocity = 40
        tiny.velocityRange = 20
        tiny.emissionLongitude = .pi
        tiny.emissionRange = .pi / 3
        tiny.spin = 2
        tiny.spinRange = 5
        tiny.scale = 0.5
        tiny.scaleRange = 0.2
        tiny.alphaSpeed = -0.12
        tiny.xAcceleration = -10
        tiny.yAcceleration = -18
        tiny.contents = petalImage

        emitter.emitterCells = [petal, tiny]
        layer.addSublayer(emitter)

        // Soft pink tint
        let tint = CALayer()
        tint.frame = bounds
        tint.backgroundColor = NSColor(calibratedRed: 1, green: 0.85, blue: 0.9, alpha: 0.06).cgColor
        layer.insertSublayer(tint, at: 0)

        DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
            emitter.birthRate = 0
        }
    }

    // MARK: - Fireworks

    private func playFireworks(on layer: CALayer, in bounds: CGRect, duration: TimeInterval) {
        let burstCount = 6
        for i in 0..<burstCount {
            let delay = Double(i) * (duration / Double(burstCount)) + Double.random(in: 0...0.3)
            DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                let center = CGPoint(
                    x: CGFloat.random(in: bounds.width * 0.15...bounds.width * 0.85),
                    y: CGFloat.random(in: bounds.height * 0.4...bounds.height * 0.85)
                )
                self.addFireworkBurst(to: layer, at: center)
            }
        }
    }

    private func addFireworkBurst(to layer: CALayer, at center: CGPoint) {
        let emitter = CAEmitterLayer()
        emitter.emitterPosition = center
        emitter.emitterSize = CGSize(width: 1, height: 1)
        emitter.emitterShape = .point
        emitter.renderMode = .oldestLast

        let hue = CGFloat.random(in: 0...1)
        let color = NSColor(hue: hue, saturation: 0.9, brightness: 1.0, alpha: 1.0)
        let color2 = NSColor(hue: hue + 0.15, saturation: 0.8, brightness: 1.0, alpha: 1.0)

        let spark = CAEmitterCell()
        spark.birthRate = 300
        spark.lifetime = 1.5
        spark.velocity = 200
        spark.velocityRange = 80
        spark.emissionRange = .pi * 2
        spark.spin = 2
        spark.spinRange = 4
        spark.scale = 0.8
        spark.scaleSpeed = -0.3
        spark.alphaSpeed = -0.7
        spark.yAcceleration = -80
        spark.contents = makeCGImage(size: CGSize(width: 8, height: 8)) { ctx in
            ctx.setFillColor(color.cgColor)
            ctx.fillEllipse(in: CGRect(x: 0, y: 0, width: 8, height: 8))
        }

        let trail = CAEmitterCell()
        trail.birthRate = 200
        trail.lifetime = 1.2
        trail.velocity = 150
        trail.velocityRange = 60
        trail.emissionRange = .pi * 2
        trail.scale = 0.4
        trail.scaleSpeed = -0.2
        trail.alphaSpeed = -0.8
        trail.yAcceleration = -60
        trail.contents = makeCGImage(size: CGSize(width: 6, height: 6)) { ctx in
            ctx.setFillColor(color2.cgColor)
            ctx.fillEllipse(in: CGRect(x: 0, y: 0, width: 6, height: 6))
        }

        emitter.emitterCells = [spark, trail]
        layer.addSublayer(emitter)

        // Flash at burst point
        let flash = CALayer()
        flash.frame = CGRect(x: center.x - 30, y: center.y - 30, width: 60, height: 60)
        flash.backgroundColor = NSColor.white.cgColor
        flash.cornerRadius = 30
        flash.opacity = 0.8
        layer.addSublayer(flash)

        let flashFade = CABasicAnimation(keyPath: "opacity")
        flashFade.fromValue = 0.8
        flashFade.toValue = 0
        flashFade.duration = 0.2
        flashFade.fillMode = .forwards
        flashFade.isRemovedOnCompletion = false
        flash.add(flashFade, forKey: "flash")

        // Stop emitting quickly (burst effect)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.08) {
            emitter.birthRate = 0
        }
    }

    // MARK: - Applause

    private func playApplause(on layer: CALayer, in bounds: CGRect, duration: TimeInterval) {
        // Warm golden glow
        let glowLayer = CAGradientLayer()
        glowLayer.frame = bounds
        glowLayer.type = .radial
        glowLayer.colors = [
            CGColor(red: 1.0, green: 0.85, blue: 0.4, alpha: 0.12),
            CGColor(red: 1.0, green: 0.75, blue: 0.3, alpha: 0.0),
        ]
        glowLayer.startPoint = CGPoint(x: 0.5, y: 0.5)
        glowLayer.endPoint = CGPoint(x: 1.0, y: 1.0)
        glowLayer.opacity = 0
        layer.addSublayer(glowLayer)

        let glowPulse = CAKeyframeAnimation(keyPath: "opacity")
        glowPulse.values = [0, 1, 0.7, 1, 0.8, 1, 0]
        glowPulse.keyTimes = [0, 0.15, 0.3, 0.5, 0.65, 0.8, 1]
        glowPulse.duration = duration
        glowPulse.fillMode = .forwards
        glowPulse.isRemovedOnCompletion = false
        glowLayer.add(glowPulse, forKey: "pulse")

        // Clap emoji particles rising from bottom
        let emitter = CAEmitterLayer()
        emitter.emitterPosition = CGPoint(x: bounds.midX, y: -10)
        emitter.emitterSize = CGSize(width: bounds.width * 0.8, height: 1)
        emitter.emitterShape = .line
        emitter.renderMode = .oldestLast

        let clapImage = makeCGImage(size: CGSize(width: 20, height: 20)) { ctx in
            ctx.setFillColor(CGColor(red: 1.0, green: 0.85, blue: 0.3, alpha: 1.0))
            // Star shape approximation
            ctx.move(to: CGPoint(x: 10, y: 20))
            ctx.addLine(to: CGPoint(x: 12, y: 13))
            ctx.addLine(to: CGPoint(x: 20, y: 12))
            ctx.addLine(to: CGPoint(x: 14, y: 8))
            ctx.addLine(to: CGPoint(x: 16, y: 0))
            ctx.addLine(to: CGPoint(x: 10, y: 5))
            ctx.addLine(to: CGPoint(x: 4, y: 0))
            ctx.addLine(to: CGPoint(x: 6, y: 8))
            ctx.addLine(to: CGPoint(x: 0, y: 12))
            ctx.addLine(to: CGPoint(x: 8, y: 13))
            ctx.closePath()
            ctx.fillPath()
        }

        let star = CAEmitterCell()
        star.birthRate = 20
        star.lifetime = 3.0
        star.velocity = 100
        star.velocityRange = 50
        star.emissionLongitude = .pi / 2
        star.emissionRange = .pi / 4
        star.spin = 1
        star.spinRange = 3
        star.scale = 1.0
        star.scaleRange = 0.4
        star.alphaSpeed = -0.3
        star.contents = clapImage

        emitter.emitterCells = [star]
        layer.addSublayer(emitter)

        DispatchQueue.main.asyncAfter(deadline: .now() + duration * 0.6) {
            emitter.birthRate = 0
        }
    }

    // MARK: - Level Up

    private func playLevelUp(on layer: CALayer, in bounds: CGRect, duration: TimeInterval) {
        // Bright beam from center
        let beam = CAGradientLayer()
        beam.frame = CGRect(x: bounds.midX - 60, y: 0, width: 120, height: bounds.height)
        beam.colors = [
            CGColor(red: 1, green: 1, blue: 0.5, alpha: 0.0),
            CGColor(red: 1, green: 1, blue: 0.6, alpha: 0.4),
            CGColor(red: 1, green: 1, blue: 0.5, alpha: 0.0),
        ]
        beam.startPoint = CGPoint(x: 0, y: 0.5)
        beam.endPoint = CGPoint(x: 1, y: 0.5)
        beam.opacity = 0
        layer.addSublayer(beam)

        // Flash in
        let beamFlash = CAKeyframeAnimation(keyPath: "opacity")
        beamFlash.values = [0, 1, 0.6, 1, 0]
        beamFlash.keyTimes = [0, 0.1, 0.3, 0.5, 1]
        beamFlash.duration = duration
        beamFlash.fillMode = .forwards
        beamFlash.isRemovedOnCompletion = false
        beam.add(beamFlash, forKey: "flash")

        // White flash overlay
        let flash = CALayer()
        flash.frame = bounds
        flash.backgroundColor = NSColor.white.cgColor
        flash.opacity = 0
        layer.addSublayer(flash)

        let whiteFlash = CAKeyframeAnimation(keyPath: "opacity")
        whiteFlash.values = [0, 0.7, 0]
        whiteFlash.keyTimes = [0, 0.08, 0.35]
        whiteFlash.duration = duration * 0.5
        whiteFlash.fillMode = .forwards
        whiteFlash.isRemovedOnCompletion = false
        flash.add(whiteFlash, forKey: "flash")

        // Rising sparkles along the beam
        let emitter = CAEmitterLayer()
        emitter.emitterPosition = CGPoint(x: bounds.midX, y: 0)
        emitter.emitterSize = CGSize(width: 120, height: 1)
        emitter.emitterShape = .line

        let sparkle = CAEmitterCell()
        sparkle.birthRate = 80
        sparkle.lifetime = 2.0
        sparkle.velocity = 300
        sparkle.velocityRange = 100
        sparkle.emissionLongitude = .pi / 2
        sparkle.emissionRange = .pi / 8
        sparkle.scale = 0.8
        sparkle.scaleSpeed = -0.3
        sparkle.alphaSpeed = -0.5
        sparkle.contents = makeCGImage(size: CGSize(width: 8, height: 8)) { ctx in
            ctx.setFillColor(CGColor(red: 1, green: 1, blue: 0.7, alpha: 1))
            ctx.fillEllipse(in: CGRect(x: 0, y: 0, width: 8, height: 8))
        }

        emitter.emitterCells = [sparkle]
        layer.addSublayer(emitter)

        DispatchQueue.main.asyncAfter(deadline: .now() + duration * 0.5) {
            emitter.birthRate = 0
        }
    }

    // MARK: - Matrix

    private func playMatrix(on layer: CALayer, in bounds: CGRect, duration: TimeInterval) {
        // Dark background
        let bg = CALayer()
        bg.frame = bounds
        bg.backgroundColor = NSColor(calibratedRed: 0, green: 0.02, blue: 0, alpha: 0.3).cgColor
        layer.addSublayer(bg)

        let chars = "abcdefghijklmnopqrstuvwxyz0123456789@#$%&*<>{}[]|/\\+=".map { String($0) }
        let columnWidth: CGFloat = 16
        let columns = Int(bounds.width / columnWidth)
        let fontSize: CGFloat = 14

        for col in 0..<columns {
            if Int.random(in: 0...2) == 0 { continue } // Skip some columns for variety
            let delay = Double.random(in: 0...1.5)
            let speed = Double.random(in: 1.5...3.5)

            DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                let columnLayer = CALayer()
                columnLayer.frame = bounds
                layer.addSublayer(columnLayer)

                let charCount = Int.random(in: 8...25)
                for row in 0..<charCount {
                    let textLayer = CATextLayer()
                    let char = chars[Int.random(in: 0..<chars.count)]
                    textLayer.string = char
                    textLayer.fontSize = fontSize
                    textLayer.alignmentMode = .center
                    textLayer.contentsScale = 2.0

                    let brightness = row == 0 ? 1.0 : max(0.3, 1.0 - Double(row) * 0.06)
                    if row == 0 {
                        textLayer.foregroundColor = CGColor(red: 0.8, green: 1, blue: 0.8, alpha: 1)
                    } else {
                        textLayer.foregroundColor = CGColor(red: 0, green: CGFloat(brightness), blue: 0, alpha: CGFloat(brightness))
                    }

                    let x = CGFloat(col) * columnWidth
                    textLayer.frame = CGRect(x: x, y: bounds.maxY + CGFloat(row) * fontSize, width: columnWidth, height: fontSize + 2)
                    columnLayer.addSublayer(textLayer)
                }

                // Animate the column falling down
                let totalHeight = bounds.height + CGFloat(charCount) * fontSize + 50
                let fall = CABasicAnimation(keyPath: "transform.translation.y")
                fall.fromValue = 0
                fall.toValue = -totalHeight
                fall.duration = speed
                fall.fillMode = .forwards
                fall.isRemovedOnCompletion = false
                columnLayer.add(fall, forKey: "fall")
            }
        }

        // Fade out bg at end
        let fadeOut = CABasicAnimation(keyPath: "opacity")
        fadeOut.fromValue = 1
        fadeOut.toValue = 0
        fadeOut.duration = 0.5
        fadeOut.beginTime = CACurrentMediaTime() + duration - 0.5
        fadeOut.fillMode = .forwards
        fadeOut.isRemovedOnCompletion = false
        bg.add(fadeOut, forKey: "fade")
    }

    // MARK: - Disco

    private func playDisco(on layer: CALayer, in bounds: CGRect, duration: TimeInterval) {
        // Dark overlay
        let bg = CALayer()
        bg.frame = bounds
        bg.backgroundColor = NSColor(white: 0, alpha: 0.15).cgColor
        layer.addSublayer(bg)

        let spotlightColors: [CGColor] = [
            CGColor(red: 1, green: 0.2, blue: 0.2, alpha: 0.2),
            CGColor(red: 0.2, green: 0.4, blue: 1.0, alpha: 0.2),
            CGColor(red: 0.2, green: 1.0, blue: 0.3, alpha: 0.2),
            CGColor(red: 1.0, green: 0.8, blue: 0.1, alpha: 0.2),
            CGColor(red: 1.0, green: 0.2, blue: 0.8, alpha: 0.2),
        ]

        for (i, color) in spotlightColors.enumerated() {
            let spotlight = CAGradientLayer()
            spotlight.type = .radial
            let size = bounds.height * 0.8
            spotlight.frame = CGRect(x: 0, y: 0, width: size, height: size)
            spotlight.colors = [color, CGColor(red: 0, green: 0, blue: 0, alpha: 0)]
            spotlight.startPoint = CGPoint(x: 0.5, y: 0.5)
            spotlight.endPoint = CGPoint(x: 1.0, y: 1.0)
            spotlight.position = CGPoint(x: bounds.midX, y: bounds.midY)
            layer.addSublayer(spotlight)

            // Sweep animation
            let sweep = CAKeyframeAnimation(keyPath: "position")
            let angle1 = Double(i) * .pi * 2.0 / Double(spotlightColors.count)
            let angle2 = angle1 + .pi
            let radius = bounds.width * 0.4
            sweep.values = [
                NSValue(point: NSPoint(x: bounds.midX + cos(angle1) * radius, y: bounds.midY + sin(angle1) * radius * 0.5)),
                NSValue(point: NSPoint(x: bounds.midX + cos(angle2) * radius, y: bounds.midY + sin(angle2) * radius * 0.5)),
                NSValue(point: NSPoint(x: bounds.midX + cos(angle1) * radius, y: bounds.midY + sin(angle1) * radius * 0.5)),
            ]
            sweep.duration = 2.0 + Double(i) * 0.3
            sweep.repeatCount = .infinity
            sweep.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
            spotlight.add(sweep, forKey: "sweep")

            // Pulse opacity
            let pulse = CABasicAnimation(keyPath: "opacity")
            pulse.fromValue = 0.6
            pulse.toValue = 1.0
            pulse.duration = 0.3 + Double(i) * 0.1
            pulse.autoreverses = true
            pulse.repeatCount = .infinity
            spotlight.add(pulse, forKey: "pulse")
        }

        // Fade everything out at end
        let fadeOut = CABasicAnimation(keyPath: "opacity")
        fadeOut.fromValue = 1
        fadeOut.toValue = 0
        fadeOut.duration = 0.5
        fadeOut.beginTime = CACurrentMediaTime() + duration - 0.5
        fadeOut.fillMode = .forwards
        fadeOut.isRemovedOnCompletion = false
        layer.add(fadeOut, forKey: "discoFade")
    }

    // MARK: - Hearts

    private func playHearts(on layer: CALayer, in bounds: CGRect) {
        let emitter = CAEmitterLayer()
        emitter.emitterPosition = CGPoint(x: bounds.midX, y: -10)
        emitter.emitterSize = CGSize(width: bounds.width * 0.6, height: 1)
        emitter.emitterShape = .line
        emitter.renderMode = .oldestLast

        let heartColors: [(CGFloat, CGFloat, CGFloat)] = [
            (1.0, 0.2, 0.3),
            (1.0, 0.4, 0.5),
            (1.0, 0.3, 0.6),
            (0.9, 0.2, 0.4),
        ]

        var cells: [CAEmitterCell] = []
        for (r, g, b) in heartColors {
            let heart = CAEmitterCell()
            heart.birthRate = 8
            heart.lifetime = 4.0
            heart.velocity = 80
            heart.velocityRange = 40
            heart.emissionLongitude = .pi / 2
            heart.emissionRange = .pi / 5
            heart.scale = 1.0
            heart.scaleRange = 0.5
            heart.alphaSpeed = -0.25
            heart.xAcceleration = CGFloat.random(in: -10...10)
            heart.contents = makeHeartImage(r: r, g: g, b: b)
            cells.append(heart)
        }

        emitter.emitterCells = cells
        layer.addSublayer(emitter)

        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            emitter.birthRate = 0
        }
    }

    private func makeHeartImage(r: CGFloat, g: CGFloat, b: CGFloat) -> CGImage? {
        return makeCGImage(size: CGSize(width: 20, height: 18)) { ctx in
            ctx.setFillColor(CGColor(red: r, green: g, blue: b, alpha: 1.0))
            // Heart using two arcs and lines
            let path = CGMutablePath()
            path.move(to: CGPoint(x: 10, y: 4))
            path.addCurve(to: CGPoint(x: 0, y: 7), control1: CGPoint(x: 10, y: 0), control2: CGPoint(x: 0, y: 0))
            path.addCurve(to: CGPoint(x: 10, y: 18), control1: CGPoint(x: 0, y: 12), control2: CGPoint(x: 10, y: 15))
            path.addCurve(to: CGPoint(x: 20, y: 7), control1: CGPoint(x: 10, y: 15), control2: CGPoint(x: 20, y: 12))
            path.addCurve(to: CGPoint(x: 10, y: 4), control1: CGPoint(x: 20, y: 0), control2: CGPoint(x: 10, y: 0))
            ctx.addPath(path)
            ctx.fillPath()
        }
    }

    // MARK: - Rage

    private func playRage(on layer: CALayer, in bounds: CGRect, duration: TimeInterval) {
        // Red pulsing vignette
        let vignette = CAGradientLayer()
        vignette.type = .radial
        vignette.frame = bounds
        vignette.colors = [
            CGColor(red: 0, green: 0, blue: 0, alpha: 0),
            CGColor(red: 0.8, green: 0, blue: 0, alpha: 0.3),
        ]
        vignette.startPoint = CGPoint(x: 0.5, y: 0.5)
        vignette.endPoint = CGPoint(x: 1.0, y: 1.0)
        vignette.opacity = 0
        layer.addSublayer(vignette)

        let pulse = CAKeyframeAnimation(keyPath: "opacity")
        pulse.values = [0, 1, 0.5, 1, 0.6, 1, 0.7, 1, 0]
        pulse.keyTimes = [0, 0.1, 0.2, 0.3, 0.45, 0.6, 0.7, 0.85, 1]
        pulse.duration = duration
        pulse.fillMode = .forwards
        pulse.isRemovedOnCompletion = false
        vignette.add(pulse, forKey: "rage")

        // Cracks spreading from edges
        let cracks = CAShapeLayer()
        cracks.frame = bounds
        cracks.strokeColor = NSColor(calibratedRed: 0.3, green: 0, blue: 0, alpha: 0.7).cgColor
        cracks.fillColor = nil
        cracks.lineWidth = 2.5
        cracks.lineCap = .round

        let crackPath = CGMutablePath()
        let edgePoints: [CGPoint] = [
            CGPoint(x: 0, y: bounds.height * 0.3),
            CGPoint(x: 0, y: bounds.height * 0.7),
            CGPoint(x: bounds.width, y: bounds.height * 0.4),
            CGPoint(x: bounds.width, y: bounds.height * 0.8),
            CGPoint(x: bounds.width * 0.3, y: bounds.height),
            CGPoint(x: bounds.width * 0.7, y: bounds.height),
        ]

        for start in edgePoints {
            crackPath.move(to: start)
            var pt = start
            for _ in 0..<Int.random(in: 4...8) {
                pt = CGPoint(
                    x: pt.x + (bounds.midX - pt.x) * CGFloat.random(in: 0.1...0.25) + CGFloat.random(in: -20...20),
                    y: pt.y + (bounds.midY - pt.y) * CGFloat.random(in: 0.1...0.25) + CGFloat.random(in: -20...20)
                )
                crackPath.addLine(to: pt)
            }
        }
        cracks.path = crackPath
        cracks.opacity = 0
        layer.addSublayer(cracks)

        let crackAnim = CABasicAnimation(keyPath: "opacity")
        crackAnim.fromValue = 0
        crackAnim.toValue = 1
        crackAnim.duration = 0.3
        crackAnim.beginTime = CACurrentMediaTime() + 0.2
        crackAnim.fillMode = .forwards
        crackAnim.isRemovedOnCompletion = false
        cracks.add(crackAnim, forKey: "appear")

        // Fire emitter from bottom
        let emitter = CAEmitterLayer()
        emitter.emitterPosition = CGPoint(x: bounds.midX, y: -5)
        emitter.emitterSize = CGSize(width: bounds.width, height: 1)
        emitter.emitterShape = .line

        let flame = CAEmitterCell()
        flame.birthRate = 40
        flame.lifetime = 1.5
        flame.velocity = 60
        flame.velocityRange = 30
        flame.emissionLongitude = .pi / 2
        flame.emissionRange = .pi / 6
        flame.scale = 1.2
        flame.scaleSpeed = -0.5
        flame.alphaSpeed = -0.6
        flame.contents = makeCGImage(size: CGSize(width: 12, height: 12)) { ctx in
            ctx.setFillColor(CGColor(red: 1, green: 0.4, blue: 0, alpha: 0.8))
            ctx.fillEllipse(in: CGRect(x: 0, y: 0, width: 12, height: 12))
        }

        let ember = CAEmitterCell()
        ember.birthRate = 20
        ember.lifetime = 2.0
        ember.velocity = 40
        ember.velocityRange = 20
        ember.emissionLongitude = .pi / 2
        ember.emissionRange = .pi / 3
        ember.scale = 0.5
        ember.alphaSpeed = -0.4
        ember.contents = makeCGImage(size: CGSize(width: 6, height: 6)) { ctx in
            ctx.setFillColor(CGColor(red: 1, green: 0.7, blue: 0, alpha: 1))
            ctx.fillEllipse(in: CGRect(x: 0, y: 0, width: 6, height: 6))
        }

        emitter.emitterCells = [flame, ember]
        layer.addSublayer(emitter)

        DispatchQueue.main.asyncAfter(deadline: .now() + duration * 0.6) {
            emitter.birthRate = 0
        }
    }

    // MARK: - Bubbles

    private func playBubbles(on layer: CALayer, in bounds: CGRect) {
        let emitter = CAEmitterLayer()
        emitter.emitterPosition = CGPoint(x: bounds.midX, y: -20)
        emitter.emitterSize = CGSize(width: bounds.width * 0.8, height: 1)
        emitter.emitterShape = .line
        emitter.renderMode = .oldestLast

        let bubbleImage = makeCGImage(size: CGSize(width: 30, height: 30)) { ctx in
            // Outer ring
            ctx.setStrokeColor(CGColor(red: 0.8, green: 0.9, blue: 1.0, alpha: 0.5))
            ctx.setLineWidth(1.5)
            ctx.strokeEllipse(in: CGRect(x: 1, y: 1, width: 28, height: 28))
            // Highlight
            ctx.setFillColor(CGColor(red: 1, green: 1, blue: 1, alpha: 0.3))
            ctx.fillEllipse(in: CGRect(x: 7, y: 16, width: 8, height: 6))
            // Subtle fill
            ctx.setFillColor(CGColor(red: 0.7, green: 0.85, blue: 1.0, alpha: 0.08))
            ctx.fillEllipse(in: CGRect(x: 1, y: 1, width: 28, height: 28))
        }

        let bubble = CAEmitterCell()
        bubble.birthRate = 12
        bubble.lifetime = 5.0
        bubble.velocity = 50
        bubble.velocityRange = 25
        bubble.emissionLongitude = .pi / 2
        bubble.emissionRange = .pi / 6
        bubble.scale = 0.8
        bubble.scaleRange = 0.6
        bubble.alphaSpeed = -0.15
        bubble.xAcceleration = 3
        bubble.contents = bubbleImage

        // Wobble via spin
        bubble.spin = 0
        bubble.spinRange = 0.5

        emitter.emitterCells = [bubble]
        layer.addSublayer(emitter)

        DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
            emitter.birthRate = 0
        }
    }

    // MARK: - Sparkle

    private func playSparkle(on layer: CALayer, in bounds: CGRect, duration: TimeInterval) {
        let sparkCount = 30
        for i in 0..<sparkCount {
            let delay = Double(i) * (duration * 0.7 / Double(sparkCount)) + Double.random(in: 0...0.3)
            DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                let pos = CGPoint(
                    x: CGFloat.random(in: bounds.width * 0.05...bounds.width * 0.95),
                    y: CGFloat.random(in: bounds.height * 0.05...bounds.height * 0.95)
                )
                self.addSparkle(to: layer, at: pos)
            }
        }
    }

    private func addSparkle(to layer: CALayer, at pos: CGPoint) {
        let size: CGFloat = CGFloat.random(in: 15...35)
        let sparkLayer = CAShapeLayer()
        sparkLayer.frame = CGRect(x: pos.x - size, y: pos.y - size, width: size * 2, height: size * 2)

        // 4-pointed star
        let path = CGMutablePath()
        let center = CGPoint(x: size, y: size)
        let outer = size
        let inner = size * 0.25

        for i in 0..<8 {
            let angle = CGFloat(i) * .pi / 4 - .pi / 2
            let r = i % 2 == 0 ? outer : inner
            let pt = CGPoint(x: center.x + cos(angle) * r, y: center.y + sin(angle) * r)
            if i == 0 { path.move(to: pt) } else { path.addLine(to: pt) }
        }
        path.closeSubpath()

        sparkLayer.path = path
        sparkLayer.fillColor = NSColor.white.cgColor
        sparkLayer.shadowColor = CGColor(red: 0.8, green: 0.9, blue: 1, alpha: 1)
        sparkLayer.shadowRadius = 8
        sparkLayer.shadowOpacity = 1
        sparkLayer.shadowOffset = .zero
        sparkLayer.opacity = 0
        layer.addSublayer(sparkLayer)

        // Pop in, twinkle, pop out
        let anim = CAKeyframeAnimation(keyPath: "opacity")
        anim.values = [0, 1, 0.4, 1, 0]
        anim.keyTimes = [0, 0.15, 0.4, 0.6, 1]
        anim.duration = Double.random(in: 0.6...1.2)
        anim.fillMode = .forwards
        anim.isRemovedOnCompletion = false
        sparkLayer.add(anim, forKey: "twinkle")

        let rotate = CABasicAnimation(keyPath: "transform.rotation.z")
        rotate.fromValue = 0
        rotate.toValue = CGFloat.pi / 4
        rotate.duration = anim.duration
        rotate.fillMode = .forwards
        rotate.isRemovedOnCompletion = false
        sparkLayer.add(rotate, forKey: "rotate")

        let scale = CAKeyframeAnimation(keyPath: "transform.scale")
        scale.values = [0.3, 1.2, 1.0, 1.1, 0.3]
        scale.keyTimes = anim.keyTimes
        scale.duration = anim.duration
        scale.fillMode = .forwards
        scale.isRemovedOnCompletion = false
        sparkLayer.add(scale, forKey: "scale")
    }

    // MARK: - Glitch

    private func playGlitch(on layer: CALayer, in bounds: CGRect, duration: TimeInterval) {
        let glitchCount = 12
        for i in 0..<glitchCount {
            let delay = Double(i) * (duration / Double(glitchCount))
            DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                self.addGlitchFrame(to: layer, in: bounds)
            }
        }

        // Scan lines
        let scanLines = CALayer()
        scanLines.frame = bounds
        scanLines.opacity = 0.15
        let lineSpacing: CGFloat = 4
        let scanImage = self.makeCGImage(size: CGSize(width: 4, height: lineSpacing * 2)) { ctx in
            ctx.setFillColor(CGColor(red: 0, green: 0, blue: 0, alpha: 0.4))
            ctx.fill(CGRect(x: 0, y: 0, width: 4, height: lineSpacing))
        }
        if let img = scanImage {
            scanLines.backgroundColor = NSColor(patternImage: NSImage(cgImage: img, size: NSSize(width: 4, height: lineSpacing * 2))).cgColor
        }
        layer.addSublayer(scanLines)

        let scanFade = CAKeyframeAnimation(keyPath: "opacity")
        scanFade.values = [0, 0.15, 0.1, 0.2, 0.15, 0]
        scanFade.keyTimes = [0, 0.1, 0.3, 0.5, 0.8, 1]
        scanFade.duration = duration
        scanFade.fillMode = .forwards
        scanFade.isRemovedOnCompletion = false
        scanLines.add(scanFade, forKey: "scan")
    }

    private func addGlitchFrame(to layer: CALayer, in bounds: CGRect) {
        // Random colored bars
        let barCount = Int.random(in: 2...5)
        for _ in 0..<barCount {
            let bar = CALayer()
            let h = CGFloat.random(in: 5...40)
            let y = CGFloat.random(in: 0...bounds.height)
            let offset = CGFloat.random(in: -30...30)
            bar.frame = CGRect(x: offset, y: y, width: bounds.width, height: h)

            let colors: [CGColor] = [
                CGColor(red: 1, green: 0, blue: 0, alpha: 0.15),
                CGColor(red: 0, green: 1, blue: 0, alpha: 0.15),
                CGColor(red: 0, green: 0, blue: 1, alpha: 0.15),
                CGColor(red: 1, green: 0, blue: 1, alpha: 0.12),
                CGColor(red: 0, green: 1, blue: 1, alpha: 0.12),
            ]
            bar.backgroundColor = colors[Int.random(in: 0..<colors.count)]
            bar.opacity = 0
            layer.addSublayer(bar)

            let flash = CAKeyframeAnimation(keyPath: "opacity")
            flash.values = [0, 1, 0]
            flash.keyTimes = [0, 0.3, 1]
            flash.duration = Double.random(in: 0.05...0.15)
            flash.fillMode = .forwards
            flash.isRemovedOnCompletion = false
            bar.add(flash, forKey: "flash")
        }

        // RGB split effect - offset colored layers
        let rgbLayers: [(CGFloat, CGFloat, CGFloat, CGFloat)] = [
            (1, 0, 0, -8),  // red shift left
            (0, 0, 1, 8),   // blue shift right
        ]

        for (r, g, b, xOff) in rgbLayers {
            let rgbBar = CALayer()
            let h = CGFloat.random(in: 20...80)
            let y = CGFloat.random(in: 0...bounds.height)
            rgbBar.frame = CGRect(x: xOff, y: y, width: bounds.width, height: h)
            rgbBar.backgroundColor = CGColor(red: r, green: g, blue: b, alpha: 0.1)
            rgbBar.opacity = 0
            layer.addSublayer(rgbBar)

            let flash = CAKeyframeAnimation(keyPath: "opacity")
            flash.values = [0, 1, 0]
            flash.keyTimes = [0, 0.2, 1]
            flash.duration = 0.1
            flash.fillMode = .forwards
            flash.isRemovedOnCompletion = false
            rgbBar.add(flash, forKey: "rgbFlash")
        }
    }

    // MARK: - Glass Breaking

    private func playGlassBreaking(on layer: CALayer, in bounds: CGRect, duration: TimeInterval) {
        // Impact point
        let impactX = bounds.midX + CGFloat.random(in: -100...100)
        let impactY = bounds.midY + CGFloat.random(in: -80...80)
        let impact = CGPoint(x: impactX, y: impactY)

        // White flash at impact
        let flash = CALayer()
        flash.frame = bounds
        flash.backgroundColor = NSColor.white.cgColor
        flash.opacity = 0
        layer.addSublayer(flash)

        let flashAnim = CAKeyframeAnimation(keyPath: "opacity")
        flashAnim.values = [0, 0.5, 0]
        flashAnim.keyTimes = [0, 0.05, 0.25]
        flashAnim.duration = 0.5
        flashAnim.fillMode = .forwards
        flashAnim.isRemovedOnCompletion = false
        flash.add(flashAnim, forKey: "flash")

        // Radial cracks from impact point
        let crackLayer = CAShapeLayer()
        crackLayer.frame = bounds
        crackLayer.strokeColor = NSColor(white: 0.9, alpha: 0.8).cgColor
        crackLayer.fillColor = nil
        crackLayer.lineWidth = 2
        crackLayer.lineCap = .round
        crackLayer.lineJoin = .round
        crackLayer.shadowColor = NSColor.white.cgColor
        crackLayer.shadowRadius = 3
        crackLayer.shadowOpacity = 0.5
        crackLayer.shadowOffset = .zero

        let crackPath = CGMutablePath()
        let rayCount = Int.random(in: 12...20)

        for i in 0..<rayCount {
            let baseAngle = (CGFloat(i) / CGFloat(rayCount)) * .pi * 2
            let angle = baseAngle + CGFloat.random(in: -0.15...0.15)
            let length = CGFloat.random(in: 100...max(bounds.width, bounds.height) * 0.6)

            crackPath.move(to: impact)
            var pt = impact
            var dist: CGFloat = 0
            while dist < length {
                let step = CGFloat.random(in: 20...60)
                dist += step
                let jitter = CGFloat.random(in: -12...12)
                pt = CGPoint(
                    x: impact.x + cos(angle) * dist + cos(angle + .pi / 2) * jitter,
                    y: impact.y + sin(angle) * dist + sin(angle + .pi / 2) * jitter
                )
                crackPath.addLine(to: pt)

                // Sub-cracks / branches
                if Bool.random() && dist > 40 {
                    let branchAngle = angle + CGFloat.random(in: -0.8...0.8)
                    let branchLen = CGFloat.random(in: 20...50)
                    crackPath.move(to: pt)
                    crackPath.addLine(to: CGPoint(
                        x: pt.x + cos(branchAngle) * branchLen,
                        y: pt.y + sin(branchAngle) * branchLen
                    ))
                    crackPath.move(to: pt)
                }
            }
        }

        // Concentric rings around impact
        for ring in 1...3 {
            let radius = CGFloat(ring) * CGFloat.random(in: 40...70)
            let segments = Int.random(in: 6...12)
            for s in 0..<segments {
                let a1 = (CGFloat(s) / CGFloat(segments)) * .pi * 2
                let a2 = (CGFloat(s + 1) / CGFloat(segments)) * .pi * 2
                let r1 = radius + CGFloat.random(in: -10...10)
                let r2 = radius + CGFloat.random(in: -10...10)
                crackPath.move(to: CGPoint(x: impact.x + cos(a1) * r1, y: impact.y + sin(a1) * r1))
                crackPath.addLine(to: CGPoint(x: impact.x + cos(a2) * r2, y: impact.y + sin(a2) * r2))
            }
        }

        crackLayer.path = crackPath
        crackLayer.opacity = 0
        layer.addSublayer(crackLayer)

        // Animate cracks appearing with stroke
        let strokeAnim = CABasicAnimation(keyPath: "strokeEnd")
        strokeAnim.fromValue = 0
        strokeAnim.toValue = 1
        strokeAnim.duration = 0.3
        strokeAnim.fillMode = .forwards
        strokeAnim.isRemovedOnCompletion = false
        crackLayer.add(strokeAnim, forKey: "stroke")

        let crackAppear = CABasicAnimation(keyPath: "opacity")
        crackAppear.fromValue = 0
        crackAppear.toValue = 1
        crackAppear.duration = 0.05
        crackAppear.fillMode = .forwards
        crackAppear.isRemovedOnCompletion = false
        crackLayer.add(crackAppear, forKey: "appear")

        // Glass shard particles falling
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            let emitter = CAEmitterLayer()
            emitter.emitterPosition = impact
            emitter.emitterSize = CGSize(width: 80, height: 80)
            emitter.emitterShape = .rectangle

            let shard = CAEmitterCell()
            shard.birthRate = 60
            shard.lifetime = 2.0
            shard.velocity = 120
            shard.velocityRange = 80
            shard.emissionRange = .pi * 2
            shard.spin = 3
            shard.spinRange = 6
            shard.scale = 0.8
            shard.scaleRange = 0.5
            shard.alphaSpeed = -0.5
            shard.yAcceleration = -200
            shard.contents = self.makeCGImage(size: CGSize(width: 10, height: 14)) { ctx in
                ctx.setFillColor(CGColor(red: 0.85, green: 0.9, blue: 1.0, alpha: 0.6))
                // Triangular shard
                ctx.move(to: CGPoint(x: 0, y: 0))
                ctx.addLine(to: CGPoint(x: 10, y: 4))
                ctx.addLine(to: CGPoint(x: 6, y: 14))
                ctx.addLine(to: CGPoint(x: 1, y: 10))
                ctx.closePath()
                ctx.fillPath()
                // Highlight edge
                ctx.setStrokeColor(CGColor(red: 1, green: 1, blue: 1, alpha: 0.4))
                ctx.setLineWidth(0.5)
                ctx.move(to: CGPoint(x: 0, y: 0))
                ctx.addLine(to: CGPoint(x: 10, y: 4))
                ctx.strokePath()
            }

            let dust = CAEmitterCell()
            dust.birthRate = 40
            dust.lifetime = 1.5
            dust.velocity = 60
            dust.velocityRange = 40
            dust.emissionRange = .pi * 2
            dust.scale = 0.3
            dust.scaleRange = 0.2
            dust.alphaSpeed = -0.7
            dust.contents = self.makeCGImage(size: CGSize(width: 4, height: 4)) { ctx in
                ctx.setFillColor(CGColor(red: 0.9, green: 0.95, blue: 1.0, alpha: 0.5))
                ctx.fillEllipse(in: CGRect(x: 0, y: 0, width: 4, height: 4))
            }

            emitter.emitterCells = [shard, dust]
            layer.addSublayer(emitter)

            DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                emitter.birthRate = 0
            }
        }

        // Fade out cracks at end
        let fadeOut = CABasicAnimation(keyPath: "opacity")
        fadeOut.fromValue = 1
        fadeOut.toValue = 0
        fadeOut.duration = 0.5
        fadeOut.beginTime = CACurrentMediaTime() + duration - 0.5
        fadeOut.fillMode = .forwards
        fadeOut.isRemovedOnCompletion = false
        crackLayer.add(fadeOut, forKey: "fadeOut")
    }
}
