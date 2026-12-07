package p.logging
{
   import flash.events.Event;
   
   public class LogEvent extends Event
   {
      
      public static const LOG:String = "log";
      
      private var _formattedMessage:String;
      
      public var level:int;
      
      private var _params:Array;
      
      private var _message:String;
      
      public function LogEvent(param1:String = "", param2:Array = null, param3:int = 0)
      {
         super(LogEvent.LOG,false,false);
         this._message = param1 == null ? "" : param1;
         this._params = param2 == null ? [] : param2;
         this._formattedMessage = null;
         this.level = param3;
      }
      
      public static function getLevelString(param1:uint) : String
      {
         switch(param1)
         {
            case LogEventLevel.INFO:
               return "INFO";
            case LogEventLevel.DEBUG:
               return "DEBUG";
            case LogEventLevel.ERROR:
               return "ERROR";
            case LogEventLevel.WARN:
               return "WARN";
            case LogEventLevel.FATAL:
               return "FATAL";
            case LogEventLevel.ALL:
               return "ALL";
            default:
               return "UNKNOWN";
         }
      }
      
      public function get message() : String
      {
         var _loc1_:int = 0;
         if(this._formattedMessage == null)
         {
            this._formattedMessage = this._message;
            _loc1_ = 0;
            while(_loc1_ < this._params.length)
            {
               this._formattedMessage = this._formattedMessage.replace(new RegExp("\\{" + _loc1_ + "\\}","g"),this._params[_loc1_]);
               _loc1_++;
            }
         }
         return this._formattedMessage;
      }
      
      override public function clone() : Event
      {
         return new LogEvent(this._message,this._params,this.level);
      }
      
      public function set message(param1:String) : void
      {
         this._formattedMessage = param1;
         this._message = "";
         this._params = [];
      }
   }
}

