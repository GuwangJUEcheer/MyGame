package swap
{
   import flash.display.DisplayObject;
   import flash.display.DisplayObjectContainer;
   
   public interface ISwappable
   {
      
      function get target1() : DisplayObject;
      
      function get container() : DisplayObjectContainer;
      
      function set container(param1:DisplayObjectContainer) : void;
      
      function set target1(param1:DisplayObject) : void;
      
      function get target2() : DisplayObject;
      
      function set target2(param1:DisplayObject) : void;
      
      function goon() : void;
      
      function get isSwapping() : Boolean;
      
      function start() : void;
      
      function get duration() : Number;
      
      function pause() : void;
      
      function set duration(param1:Number) : void;
      
      function end() : void;
   }
}

