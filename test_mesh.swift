import RealityKit

@MainActor
func test() {
    let _ = MeshResource.generateCylinder(height: 1.0, radius: 1.0)
    let _ = MeshResource.generateCone(height: 1.0, radius: 1.0)
}
