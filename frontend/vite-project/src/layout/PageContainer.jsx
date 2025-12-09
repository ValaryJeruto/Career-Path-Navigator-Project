import Header from "./Header";
import Sidebar from "./Sidebar";

export default function PageContainer({ children }) {
  return (
    <div className="layout">
      <Sidebar />
      <main className="content">
        <Header />
        {children}
      </main>
    </div>
  );
}
