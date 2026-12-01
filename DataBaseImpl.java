import java.io.FileOutputStream;
import java.io.IOException;
import java.io.ObjectOutputStream;
import java.rmi.Remote;
import java.rmi.server.UnicastRemoteObject;
import java.util.Map;
import java.util.Objects;
import java.util.concurrent.ConcurrentSkipListMap;

/**
 * RMI-Server: implementiert die Datenbank und veröffentlicht ihren Stub in einer Datei.
 * Die Klasse enthält bewusst auch das Hauptprogramm, damit keine weitere Klasse nötig ist.
 */
public class DataBaseImpl implements DataBase {

	private static final String DEFAULT_STUB_FILE = "dbstub.ser";
	private static final int INDEX_NOT_FOUND = -1;

	/**
	 * RMI hält exportierte Objekte nur schwach. Ohne diese starke Referenz könnte der
	 * Garbage Collector die Datenbank einsammeln, sobald main() beendet ist.
	 */
	private static DataBaseImpl exportedDatabase;

	/**
	 * Mehrere Clients rufen parallel in eigenen RMI-Threads auf, daher eine thread-sichere Map.
	 * Sortiert nach Index, damit {@link #getIndex(String)} bei doppelten Werten
	 * deterministisch den kleinsten Index liefert.
	 */
	private final Map<Integer, String> records = new ConcurrentSkipListMap<>();

	@Override
	public String getRecord(int index) {
		return records.get(index);
	}

	@Override
	public void addRecord(int index, String record) {
		records.put(index, Objects.requireNonNull(record, "record darf nicht null sein"));
	}

	@Override
	public int getSize() {
		return records.size();
	}

	@Override
	public int getIndex(String record) {
		return records.entrySet().stream()
				.filter(entry -> entry.getValue().equals(record))
				.map(Map.Entry::getKey)
				.findFirst()
				.orElse(INDEX_NOT_FOUND);
	}

	@Override
	public DBResult getRecordObj(int index) {
		String value = records.get(index);
		if (value == null) {
			return null;
		}
		DBResult result = new DBResult();
		result.setKey(index);
		result.setValue(value);
		return result;
	}

	public static void main(String[] args) throws IOException {
		String stubFile = args.length > 0 ? args[0] : DEFAULT_STUB_FILE;

		exportedDatabase = new DataBaseImpl();
		// Port 0: RMI wählt einen freien Port; er steckt anschließend im Stub.
		Remote stub = UnicastRemoteObject.exportObject(exportedDatabase, 0);

		try {
			writeStubToFile(stubFile, stub);
		} catch (IOException e) {
			// Sonst bliebe die JVM durch die RMI-Threads ohne veröffentlichten Stub am Leben.
			UnicastRemoteObject.unexportObject(exportedDatabase, true);
			throw e;
		}
		System.out.println("DataBase-Server läuft, Stub liegt in " + stubFile);
	}

	private static void writeStubToFile(String fileName, Remote stub) throws IOException {
		try (ObjectOutputStream out = new ObjectOutputStream(new FileOutputStream(fileName))) {
			out.writeObject(stub);
		}
	}
}
