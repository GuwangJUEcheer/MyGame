package com.mxw.uifl.base.controls
{
   import com.mxw.common.gameCommon.display.UISwfMovieClipAgent;
   import flash.display.DisplayObject;
   import flash.events.Event;
   
   public class ProgramButton extends MButton3
   {
      
      private var _style:Object;
      
      private var _skinLoader:UISwfMovieClipAgent;
      
      public function ProgramButton()
      {
         super();
      }
      
      public function get style() : Object
      {
         return this._style;
      }
      
      override protected function updateDisplayList() : void
      {
         if(_width == 0 || _height == 0)
         {
            return;
         }
         var _loc1_:DisplayObject = _selected ? selectedUpSkin : upSkin;
         graphics.clear();
         graphics.beginFill(0,0);
         graphics.drawRect(0,0,_width,_height);
         graphics.endFill();
         if(!_loc1_)
         {
            return;
         }
         if(!_isScale9Grid && tf.width > _width - paddingLeft - paddingRight)
         {
            tf.x = paddingLeft + 2;
            updateScrollText();
         }
         else
         {
            tf.mask = null;
            _canScroll = false;
            stopScrollText();
            tf.x = paddingLeft + (_width - tf.width - paddingLeft - paddingRight) / 2;
         }
      }
      
      public function set style(param1:Object) : void
      {
         var _loc2_:UISwfMovieClipAgent = null;
         if(param1)
         {
            this._style = param1;
            if(this._style.hasOwnProperty("upSkin"))
            {
               this._skinLoader = new UISwfMovieClipAgent(this._style.upSkin,true);
               upSkin = this._skinLoader.mcIgnoreLoading;
               if(this._skinLoader.content)
               {
                  setRealSize();
                  measure();
               }
               else
               {
                  this._skinLoader.addEventListener(Event.COMPLETE,this.loadSkinComplete);
               }
            }
            if(this._style.hasOwnProperty("selectedUpSkin"))
            {
               _loc2_ = new UISwfMovieClipAgent(this._style.selectedUpSkin,true);
               selectedUpSkin = _loc2_.mcIgnoreLoading;
            }
            if(selectedUpSkin == null)
            {
               selectedUpSkin = upSkin;
            }
            drawSkin();
         }
      }
      
      public function setSkins(param1:DisplayObject, param2:DisplayObject) : void
      {
         if(param1)
         {
            this.upSkin = param1;
            setRealSize();
         }
         if(param2)
         {
            this.selectedUpSkin = param2;
         }
         if(param2 == null)
         {
            param2 = upSkin;
         }
         drawSkin();
         measure();
      }
      
      private function loadSkinComplete(param1:Event) : void
      {
         if(param1)
         {
            this._skinLoader.removeEventListener(Event.COMPLETE,this.loadSkinComplete);
         }
         this._skinLoader = null;
         setRealSize();
         measure();
      }
   }
}

