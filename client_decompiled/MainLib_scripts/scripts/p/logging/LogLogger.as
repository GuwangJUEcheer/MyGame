package p.logging
{
   import flash.events.EventDispatcher;
   
   public class LogLogger extends EventDispatcher implements ILogger
   {
      
      private var _category:String;
      
      public function LogLogger(param1:String)
      {
         super();
         this._category = param1;
      }
      
      public function log(param1:int, param2:String, ... rest) : void
      {
         if(hasEventListener(LogEvent.LOG))
         {
            dispatchEvent(new LogEvent(param2,rest,param1));
         }
      }
      
      public function error(param1:String, ... rest) : void
      {
         if(hasEventListener(LogEvent.LOG))
         {
            dispatchEvent(new LogEvent(param1,rest,LogEventLevel.ERROR));
         }
      }
      
      public function warn(param1:String, ... rest) : void
      {
         if(hasEventListener(LogEvent.LOG))
         {
            dispatchEvent(new LogEvent(param1,rest,LogEventLevel.WARN));
         }
      }
      
      public function info(param1:String, ... rest) : void
      {
         if(hasEventListener(LogEvent.LOG))
         {
            dispatchEvent(new LogEvent(param1,rest,LogEventLevel.INFO));
         }
      }
      
      public function debug(param1:String, ... rest) : void
      {
         if(hasEventListener(LogEvent.LOG))
         {
            dispatchEvent(new LogEvent(param1,rest,LogEventLevel.DEBUG));
         }
      }
      
      public function fatal(param1:String, ... rest) : void
      {
         if(hasEventListener(LogEvent.LOG))
         {
            dispatchEvent(new LogEvent(param1,rest,LogEventLevel.FATAL));
         }
      }
      
      public function get category() : String
      {
         return this._category;
      }
   }
}

