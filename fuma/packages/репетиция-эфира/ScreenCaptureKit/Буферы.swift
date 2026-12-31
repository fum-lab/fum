import os
import CoreMedia
import Synchronization

@available(macOS 15, *)
public final class БуферыЭфира: Sendable {
    public enum Ошибка: Error { case исчерпано, закрыто, нетБуфера }
    private static let последний = Mutex<Int64>(0)
    private struct Состояние {
        var закрыто = false
        var порции = [Int64: ПорцияЭфира]()
    }
    // Заимствованные объекты Core Media не покидают защищённое состояние.
    private let память = OSAllocatedUnfairLock(uncheckedState: Состояние())

    func сохранить(_ порция: ПорцияЭфира) throws -> ПорцияЭфира.Ссылка {
        let номер = try Self.последний.withLock { n in
            guard n < Int64.max else { throw Ошибка.исчерпано }
            n += 1
            return n
        }
        let ссылка = try порция.ссылка(номер)
        try память.withLockUnchecked { состояние in
            guard !состояние.закрыто else { throw Ошибка.закрыто }
            состояние.порции[номер] = порция
        }
        return ссылка
    }

    public func освободить(_ ссылка: ПорцияЭфира.Ссылка) {
        память.withLockUnchecked { состояние in
            состояние.порции[ссылка.номер] = nil
        }
    }

    func закрыть() {
        память.withLockUnchecked { состояние in
            состояние.закрыто = true
            состояние.порции.removeAll()
        }
    }

    @available(macOS 26, *)
    public func звук(_ срез: СрезЗвука, позиция: CMTime) throws -> CMReadySampleBuffer<CMSampleBuffer.DynamicContent> {
        try память.withLockUnchecked { состояние in
            guard let p = состояние.порции[срез.номер] else { throw Ошибка.нетБуфера }
            let результат = try срез.подготовить(p, адрес: срез.номер, позиция: позиция)
            состояние.порции[срез.номер] = nil
            return результат
        }
    }
}
