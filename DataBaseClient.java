import java.io.FileInputStream;
import java.io.IOException;
import java.io.ObjectInputStream;
import java.rmi.RemoteException;
import java.util.Map;
import java.util.TreeMap;

public class DataBaseClient {

	private static final String DEFAULT_STUB_FILE = "dbstub.ser";

	private static final Map<Integer, String> TABLE = new TreeMap<>(Map.of(
			4101, "Appen",
			4102, "Ahrensburg",
			4103, "Wedel",
			4104, "Aumühle",
			4105, "Seevetal",
			4106, "Quickborn"));

	public static void main(String[] args) throws IOException, ClassNotFoundException {
		DataBase database = readStubFromFile(args.length > 0 ? args[0] : DEFAULT_STUB_FILE);

		for (Map.Entry<Integer, String> entry : TABLE.entrySet()) {
			database.addRecord(entry.getKey(), entry.getValue());
		}
		printRecord(database, 4103);
		printRecord(database, 4107);

		int size = database.getSize();
		System.out.println("getSize() = " + size
				+ (size == TABLE.size() ? " (korrekt)" : " (erwartet: " + TABLE.size() + ")"));

		// Aufgabe 3a
		System.out.println("getIndex(\"Wedel\") = " + database.getIndex("Wedel"));
		System.out.println("getIndex(\"Hamburg\") = " + database.getIndex("Hamburg"));

		// Aufgabe 3b
		System.out.println("getRecordObj(4103) = " + database.getRecordObj(4103));
		System.out.println("getRecordObj(4107) = " + database.getRecordObj(4107));
	}

	private static void printRecord(DataBase database, int index) throws RemoteException {
		System.out.println("getRecord(" + index + ") = " + database.getRecord(index));
	}

	private static DataBase readStubFromFile(String fileName) throws IOException, ClassNotFoundException {
		try (ObjectInputStream in = new ObjectInputStream(new FileInputStream(fileName))) {
			return (DataBase) in.readObject();
		}
	}
}
