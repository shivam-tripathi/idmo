import { Toaster } from 'react-hot-toast';
import Dashboard from './pages/Dashboard'

function App() {
  return (
    <div className="App">
      <Dashboard />
      <Toaster position="top-right" />
    </div>
  )
}

export default App