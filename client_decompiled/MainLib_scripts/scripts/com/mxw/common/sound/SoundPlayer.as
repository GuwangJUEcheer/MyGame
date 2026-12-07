package com.mxw.common.sound
{
   import com.mxw.common.ImgUtil;
   import com.mxw.common.gameCommon.managers.SwfLibManager;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.tools.ImgType;
   import flash.events.Event;
   import flash.events.EventDispatcher;
   import flash.events.IEventDispatcher;
   import flash.media.Sound;
   import flash.media.SoundChannel;
   import flash.media.SoundTransform;
   
   public class SoundPlayer extends EventDispatcher
   {
      
      private var _mute:Boolean;
      
      private var _crtSoundChannel:Array;
      
      private var _crtSoundPlay:Array;
      
      private var _volume:Number = 1;
      
      public function SoundPlayer(param1:IEventDispatcher = null)
      {
         super(param1);
         this._crtSoundPlay = [];
         this._crtSoundChannel = [];
      }
      
      public function set mute(param1:Boolean) : void
      {
         this._mute = param1;
         if(this._mute)
         {
            while(this._crtSoundChannel.length > 0)
            {
               this.removeSoundByIndex(0);
            }
         }
      }
      
      private function removeSoundByIndex(param1:int) : void
      {
         var _loc2_:SoundChannel = null;
         if(param1 != -1)
         {
            _loc2_ = this._crtSoundChannel[param1] as SoundChannel;
            _loc2_.removeEventListener(Event.SOUND_COMPLETE,this.soundCompleteHandler);
            _loc2_.stop();
            this._crtSoundChannel.splice(param1,1);
            this._crtSoundPlay.splice(param1,1);
         }
      }
      
      public function get mute() : Boolean
      {
         return this._mute;
      }
      
      public function get volume() : Number
      {
         return this._volume;
      }
      
      public function set volume(param1:Number) : void
      {
         this._volume = Math.max(0,Math.min(1,param1));
         var _loc2_:int = 0;
         while(_loc2_ < this._crtSoundChannel.length)
         {
            SoundChannel(this._crtSoundChannel[_loc2_]).soundTransform = new SoundTransform(this._volume);
            _loc2_++;
         }
      }
      
      public function play(param1:String, param2:Boolean = false) : void
      {
         var _loc6_:Sound = null;
         var _loc7_:SoundChannel = null;
         var _loc3_:Object = ImgUtil.getImg(ImgType.Etc,"Sound");
         _loc3_ = ObjectAccessor.getFromObject(_loc3_,param1);
         var _loc4_:String = ObjectAccessor.getFromObject(_loc3_,"swfName");
         if(this._mute)
         {
            return;
         }
         var _loc5_:int = SwfLibManager.getInstance().hasSWfLoaded(ImgUtil.getFullSwfName(_loc4_));
         if(_loc5_ == 0 || _loc5_ == -1)
         {
            SwfLibManager.getInstance().addSwfToLoad(ImgUtil.getFullSwfName(_loc4_),true,false);
         }
         else if(_loc5_ == 2)
         {
            _loc6_ = SwfLibManager.getInstance().getSoundFromClassName(param1);
            _loc7_ = _loc6_.play(0,0,new SoundTransform(this._volume));
            if(_loc7_)
            {
               _loc7_.addEventListener(Event.SOUND_COMPLETE,this.soundCompleteHandler);
               this._crtSoundPlay.push(_loc6_);
               this._crtSoundChannel.push(_loc7_);
            }
         }
      }
      
      private function soundCompleteHandler(param1:Event) : void
      {
         var _loc2_:SoundChannel = param1.currentTarget as SoundChannel;
         var _loc3_:int = this._crtSoundChannel.indexOf(_loc2_);
         this.removeSoundByIndex(_loc3_);
      }
   }
}

