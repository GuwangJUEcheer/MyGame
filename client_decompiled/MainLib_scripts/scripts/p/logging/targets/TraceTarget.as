package p.logging.targets
{
   import com.mxw.uifl.utils.TraceUtil;
   
   public class TraceTarget extends LineFormattedTarget
   {
      
      public function TraceTarget()
      {
         super();
      }
      
      override protected function internalLog(param1:String) : void
      {
         TraceUtil.debugTrace(param1);
      }
   }
}

