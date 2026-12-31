import highspy,numpy as np
from scipy.sparse import csr_matrix
def lp(c,A,b,lo,hi,cross='off',tl=100):
    h=highspy.Highs(); h.setOptionValue('output_flag',False); h.setOptionValue('solver','ipm'); h.setOptionValue('run_crossover',cross); h.setOptionValue('time_limit',float(tl))
    m=highspy.HighsLp(); m.num_col_=A.shape[1]; m.num_row_=A.shape[0]; m.col_cost_=np.array(c,float); m.col_lower_=np.array(lo,float); m.col_upper_=np.array(hi,float)
    m.row_lower_=np.full(A.shape[0],-highspy.kHighsInf); m.row_upper_=np.array(b,float); A=A.tocsr()
    m.a_matrix_.format_=highspy.MatrixFormat.kRowwise; m.a_matrix_.start_=A.indptr; m.a_matrix_.index_=A.indices; m.a_matrix_.value_=A.data
    h.passModel(m); h.run(); s=h.getSolution(); return str(h.getModelStatus()),h.getInfo().objective_function_value,np.array(s.col_value),-np.array(s.row_dual)
