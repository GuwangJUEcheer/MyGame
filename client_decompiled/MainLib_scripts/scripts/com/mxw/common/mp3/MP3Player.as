package com.mxw.common.mp3
{
   import flash.events.Event;
   import flash.events.EventDispatcher;
   import flash.events.IOErrorEvent;
   import flash.events.ProgressEvent;
   import flash.media.Sound;
   import flash.media.SoundChannel;
   import flash.media.SoundLoaderContext;
   import flash.media.SoundTransform;
   import flash.net.URLRequest;
   import flash.utils.clearInterval;
   import flash.utils.setInterval;
   
   public class MP3Player extends EventDispatcher implements IAudioPlayer
   {
      
      private var _sound:Sound;
      
      private var _status:int = AudioPlayerStatus.STOP;
      
      private var _soundChannel:SoundChannel;
      
      private var _lastStatus:int = this._status;
      
      private var _url:String;
      
      private var _checkBufferingIntervalId:Number;
      
      private var _soundTransform:SoundTransform;
      
      public function MP3Player()
      {
         super();
         this.init();
      }
      
      public function stop() : void
      {
         if(this._soundChannel == null)
         {
            return;
         }
         this._soundChannel.stop();
         this._soundChannel.removeEventListener(Event.SOUND_COMPLETE,this.doPlayComplete);
         this._soundChannel = null;
         clearInterval(this._checkBufferingIntervalId);
         this._checkBufferingIntervalId = NaN;
         this.close();
         this.setStatus(AudioPlayerStatus.STOP);
      }
      
      public function play() : void
      {
         var _loc1_:Number = Number(NaN);
         if(this._status == AudioPlayerStatus.STOP)
         {
            if(this.url)
            {
               this.load(this.url);
            }
         }
         else
         {
            _loc1_ = 0;
            if(this._soundChannel)
            {
               _loc1_ = this._soundChannel.position;
               this._soundChannel.stop();
               this._soundChannel.removeEventListener(Event.SOUND_COMPLETE,this.doPlayComplete);
            }
            this._soundChannel = this._sound.play(_loc1_,0,this._soundTransform);
            this._soundChannel.addEventListener(Event.SOUND_COMPLETE,this.doPlayComplete);
            this.setStatus(AudioPlayerStatus.PLAY);
         }
      }
      
      public function get playPosition() : uint
      {
         return this._soundChannel ? uint(this._soundChannel.position) : 0;
      }
      
      public function pause() : void
      {
         if(this._soundChannel == null)
         {
            return;
         }
         this._soundChannel.position;
         this._soundChannel.stop();
         this._soundChannel.removeEventListener(Event.SOUND_COMPLETE,this.doPlayComplete);
         this.setStatus(AudioPlayerStatus.PAUSE);
      }
      
      public function get loadedPercent() : Number
      {
         var _loc1_:Number = 0;
         if(this._sound)
         {
            if(this._sound.bytesTotal > 0)
            {
               _loc1_ = this._sound.bytesLoaded / this._sound.bytesTotal;
            }
         }
         return _loc1_;
      }
      
      private function setStatus(param1:int) : void
      {
         if(this._status == param1)
         {
            return;
         }
         this._lastStatus = this._status;
         this._status = param1;
         dispatchEvent(new AudioPlayerEvent(AudioPlayerEvent.STATUS_CHANGE));
      }
      
      public function get status() : uint
      {
         return this._status;
      }
      
      private function checkBuffering() : void
      {
         if(this._sound.isBuffering)
         {
            this.setStatus(AudioPlayerStatus.BUFFERING);
         }
         else if(this._status == AudioPlayerStatus.BUFFERING && this._lastStatus != AudioPlayerStatus.BUFFERING)
         {
            this.setStatus(this._lastStatus);
         }
      }
      
      private function init() : void
      {
         this._soundTransform = new SoundTransform();
         this._soundTransform.volume = 0.5;
      }
      
      public function get volume() : Number
      {
         return this._soundTransform.volume;
      }
      
      private function doSoundLoadProgress(param1:ProgressEvent) : void
      {
         dispatchEvent(new AudioPlayerEvent(AudioPlayerEvent.LOAD_PROGRESS));
      }
      
      private function doSoundLoadError(param1:IOErrorEvent) : void
      {
         this.setStatus(AudioPlayerStatus.STOP);
         dispatchEvent(new AudioPlayerEvent(AudioPlayerEvent.LOAD_ERROR));
      }
      
      private function doSoundLoaded(param1:Event) : void
      {
         clearInterval(this._checkBufferingIntervalId);
         this._checkBufferingIntervalId = NaN;
         if(this._status == AudioPlayerStatus.BUFFERING && this._lastStatus != AudioPlayerStatus.BUFFERING)
         {
            this.setStatus(this._lastStatus);
         }
         dispatchEvent(new AudioPlayerEvent(AudioPlayerEvent.LOAD_COMPLETE));
      }
      
      public function load(param1:String, param2:Number = 1000, param3:Boolean = false) : void
      {
         this._url = param1;
         if(this._soundChannel)
         {
            this._soundChannel.stop();
         }
         if(this._sound)
         {
            this.close();
         }
         this._sound = new Sound();
         this._sound.addEventListener(Event.COMPLETE,this.doSoundLoaded);
         this._sound.addEventListener(ProgressEvent.PROGRESS,this.doSoundLoadProgress);
         this._sound.addEventListener(IOErrorEvent.IO_ERROR,this.doSoundLoadError);
         this._sound.load(new URLRequest(this._url),new SoundLoaderContext(param2,param3));
         if(isNaN(this._checkBufferingIntervalId))
         {
            this._checkBufferingIntervalId = setInterval(this.checkBuffering,50);
         }
         this._soundChannel = this._sound.play(0,0,this._soundTransform);
         if(this._soundChannel)
         {
            this._soundChannel.addEventListener(Event.SOUND_COMPLETE,this.doPlayComplete);
            this.setStatus(AudioPlayerStatus.PLAY);
         }
      }
      
      public function replay() : void
      {
         var _loc1_:Number = 0;
         if(this._soundChannel)
         {
            this._soundChannel.stop();
            this._soundChannel.removeEventListener(Event.SOUND_COMPLETE,this.doPlayComplete);
         }
         this._soundChannel = this._sound.play(_loc1_,0,this._soundTransform);
         this._soundChannel.addEventListener(Event.SOUND_COMPLETE,this.doPlayComplete);
         this.setStatus(AudioPlayerStatus.PLAY);
      }
      
      public function get url() : String
      {
         return this._url;
      }
      
      public function get totalTime() : uint
      {
         return this._sound ? uint(Math.floor(this._sound.length * this._sound.bytesTotal / this._sound.bytesLoaded)) : 0;
      }
      
      public function set volume(param1:Number) : void
      {
         this._soundTransform.volume = param1;
         if(this._soundChannel)
         {
            this._soundChannel.soundTransform = this._soundTransform;
         }
         dispatchEvent(new AudioPlayerEvent(AudioPlayerEvent.VOLUME_CHANGE));
      }
      
      public function set playPosition(param1:uint) : void
      {
         if(this._sound == null)
         {
            return;
         }
         if(this._soundChannel)
         {
            this._soundChannel.stop();
            this._soundChannel.removeEventListener(Event.SOUND_COMPLETE,this.doPlayComplete);
         }
         this._soundChannel = this._sound.play(param1,0,this._soundTransform);
         this._soundChannel.addEventListener(Event.SOUND_COMPLETE,this.doPlayComplete);
         this.setStatus(AudioPlayerStatus.PLAY);
         dispatchEvent(new AudioPlayerEvent(AudioPlayerEvent.PLAY_POSITION_SET));
      }
      
      private function doPlayComplete(param1:Event) : void
      {
         if(this._sound.length - this._soundChannel.position > 2000)
         {
            this.play();
            return;
         }
         this.setStatus(AudioPlayerStatus.STOP);
         dispatchEvent(new AudioPlayerEvent(AudioPlayerEvent.PLAY_COMPLETE));
      }
      
      private function close() : void
      {
         if(this._sound)
         {
            try
            {
               this._sound.close();
            }
            catch(e:Error)
            {
            }
            finally
            {
               this._sound.removeEventListener(Event.COMPLETE,this.doSoundLoaded);
               this._sound.removeEventListener(ProgressEvent.PROGRESS,this.doSoundLoadProgress);
               this._sound.removeEventListener(IOErrorEvent.IO_ERROR,this.doSoundLoadError);
               this._sound = null;
            }
         }
      }
   }
}

