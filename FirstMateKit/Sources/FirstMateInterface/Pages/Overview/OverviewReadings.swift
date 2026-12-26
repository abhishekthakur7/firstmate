import FirstMateMonitoring
import FirstMateReadings

/// The same live readings that the pages follow, so that Overview and the popover measure nothing twice.
public struct OverviewReadings {
    let cpu: LiveReading<CPUReading>
    let memory: LiveReading<MemoryReading>
    let disk: LiveReading<DiskReading>
    let network: LiveReading<NetworkReading>
    let gpu: LiveReading<GPUReading>
    let energy: LiveReading<EnergyReading>
    let sensors: LiveReading<SensorReading>

    public init(
        cpu: LiveReading<CPUReading>,
        memory: LiveReading<MemoryReading>,
        disk: LiveReading<DiskReading>,
        network: LiveReading<NetworkReading>,
        gpu: LiveReading<GPUReading>,
        energy: LiveReading<EnergyReading>,
        sensors: LiveReading<SensorReading>
    ) {
        self.cpu = cpu
        self.memory = memory
        self.disk = disk
        self.network = network
        self.gpu = gpu
        self.energy = energy
        self.sensors = sensors
    }
}
