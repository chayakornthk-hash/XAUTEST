import { Routes, Route } from 'react-router-dom'
import Layout from './components/Layout'
import Dashboard from './pages/Dashboard'
import ChartPage from './pages/ChartPage'
import PredictionPage from './pages/PredictionPage'
import BenchmarkPage from './pages/BenchmarkPage'

function App() {
  return (
    <Layout>
      <Routes>
        <Route path="/" element={<Dashboard />} />
        <Route path="/chart" element={<ChartPage />} />
        <Route path="/prediction" element={<PredictionPage />} />
        <Route path="/benchmark" element={<BenchmarkPage />} />
      </Routes>
    </Layout>
  )
}

export default App
