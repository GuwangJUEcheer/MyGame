package com.mxw.uifl.controls.husong
{
   import com.mxw.common.TimerManager;
   import com.mxw.common.gameCommon.display.UISwfMovieClipAgent;
   import com.mxw.skills.effects.num.ColorNumber;
   import com.mxw.uifl.base.controls.ProgramButton;
   import com.mxw.uifl.controls.QuestDialog;
   import com.mxw.uifl.controls.familly.ProgressView;
   import com.mxw.uifl.utils.StyleUtil;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.system.ApplicationDomain;
   
   public class PrizeCardSprite extends Sprite
   {
      
      private var passtimeBg:MovieClip;
      
      private var closeBtn:ProgramButton;
      
      private var bg:MovieClip;
      
      private var title:MovieClip;
      
      private var resultCell:PrizeCard;
      
      private var startBtn:ProgramButton;
      
      private var cards:Array;
      
      private var stats:int;
      
      private var cardZq:int;
      
      private var tiaoXuanSp:MovieClip;
      
      private var cn:ColorNumber;
      
      private var cardExp:int;
      
      private var countTime:int = 10;
      
      public function PrizeCardSprite()
      {
         super();
         this.graphics.beginFill(0,0);
         this.graphics.drawRect(0,0,841,217);
         this.graphics.endFill();
         var _loc1_:UISwfMovieClipAgent = new UISwfMovieClipAgent("UISwf_HuSongCard_CardBg",true);
         if(_loc1_.content)
         {
            this.onLoadComplete(null);
         }
         else
         {
            ProgressView.showProgress(this,0);
            _loc1_.mcIgnoreLoading.addEventListener(Event.COMPLETE,this.onLoadComplete);
         }
      }
      
      private function onCloseHandler(param1:MouseEvent) : void
      {
         if(this.parent)
         {
            this.destroy();
            this.parent.removeChild(this);
         }
         QuestDialog.closeDialogOnHuSong();
      }
      
      public function updateCardValue() : void
      {
         var _loc1_:int = 0;
         var _loc2_:int = 0;
         if(this.resultCell)
         {
            this.resultCell.face = true;
            _loc1_ = HuSongQuestManager.getInstance().realExp;
            _loc2_ = HuSongQuestManager.getInstance().realZq;
            this.resultCell.text(_loc2_.toString(),_loc1_.toString());
            this.tiaoXuanSp.visible = false;
            this.closeBtn.visible = true;
         }
      }
      
      private function timerHandler() : void
      {
         var _loc1_:int = 0;
         if(this.cn)
         {
            this.cn.filters = [];
            removeChild(this.cn);
            this.cn = null;
         }
         this.cn = new ColorNumber(this.countTime,ColorNumber.NoBlue0);
         this.cn.width /= 2;
         this.cn.height /= 2;
         addChildAt(this.cn,numChildren);
         this.cn.y = this.passtimeBg.y + this.cn.height + 3;
         this.cn.x = this.passtimeBg.x + this.passtimeBg.width + 15;
         this.cn.filters = [StyleUtil.getHueFilter(-61.6)];
         if(this.countTime <= 0)
         {
            if(this.stats == 0)
            {
               this.countTime = 10;
               this.onStartHandler(null);
            }
            else if(this.stats == 1)
            {
               this.stats = 2;
               TimerManager.getInstance().remove(this.timerHandler);
               _loc1_ = Math.floor(Math.random() * this.cards.length);
               this.clickCard(this.cards[_loc1_] as PrizeCard);
            }
         }
         --this.countTime;
      }
      
      private function onStartHandler(param1:MouseEvent) : void
      {
         var _loc2_:PrizeCard = null;
         this.stats = 1;
         this.countTime = 10;
         for each(_loc2_ in this.cards)
         {
            _loc2_.click = true;
            _loc2_.face = false;
         }
         this.startBtn.visible = false;
         this.tiaoXuanSp.visible = true;
      }
      
      private function onClickCardHandler(param1:MouseEvent) : void
      {
         TimerManager.getInstance().remove(this.timerHandler);
         var _loc2_:PrizeCard = param1.currentTarget as PrizeCard;
         this.clickCard(_loc2_);
      }
      
      private function onLoadComplete(param1:Event) : void
      {
         var _loc7_:PrizeCard = null;
         var _loc8_:int = 0;
         var _loc9_:int = 0;
         if(param1)
         {
            ProgressView.hideProgress(this);
            MovieClip(param1.target).removeEventListener(Event.COMPLETE,this.onLoadComplete);
         }
         this.graphics.clear();
         var _loc2_:Class = ApplicationDomain.currentDomain.getDefinition("UISwf_HuSongCard_CardBg") as Class;
         this.bg = new _loc2_() as MovieClip;
         addChild(this.bg);
         this.bg.y = 0;
         var _loc3_:Class = ApplicationDomain.currentDomain.getDefinition("UISwf_HuSongCard_SelectPrize") as Class;
         this.title = new _loc3_() as MovieClip;
         addChild(this.title);
         this.title.x = (this.bg.width - this.title.width) / 2;
         this.title.y = -this.title.height / 2;
         this.cardExp = HuSongQuestManager.getInstance().curQuestExp;
         this.cardZq = HuSongQuestManager.getInstance().curQuestZq;
         this.cards = [];
         var _loc4_:uint = 0;
         while(_loc4_ < 5)
         {
            _loc7_ = new PrizeCard();
            addChild(_loc7_);
            _loc7_.x = 220 + 100 * _loc4_;
            _loc7_.y = 30;
            _loc7_.text(this.cardZq.toString(),this.cardExp.toString());
            _loc7_.click = false;
            _loc7_.addEventListener(MouseEvent.CLICK,this.onClickCardHandler,false,0,true);
            this.cards.push(_loc7_);
            _loc8_ = HuSongQuestManager.getInstance().curQuestExp;
            _loc9_ = HuSongQuestManager.getInstance().curQuestZq;
            if(_loc4_ == 2)
            {
               _loc8_ *= 2;
               _loc9_ *= 2;
            }
            _loc7_.text(_loc9_.toString(),_loc8_.toString());
            _loc4_++;
         }
         this.startBtn = new ProgramButton();
         this.startBtn.style = {"upSkin":"UISwf_HuSongCard_StartBtn"};
         addChild(this.startBtn);
         this.startBtn.x = (this.width - this.startBtn.width) / 2;
         this.startBtn.y = this.height - this.startBtn.height - 20;
         this.startBtn.addEventListener(MouseEvent.CLICK,this.onStartHandler,false,0,true);
         var _loc5_:Class = ApplicationDomain.currentDomain.getDefinition("UISwf_HuSongCard_TiaoXuanPrize") as Class;
         this.tiaoXuanSp = new _loc5_() as MovieClip;
         addChild(this.tiaoXuanSp);
         this.tiaoXuanSp.x = (this.width - this.tiaoXuanSp.width) / 2;
         this.tiaoXuanSp.y = this.height - this.tiaoXuanSp.height - 20;
         this.tiaoXuanSp.visible = false;
         this.closeBtn = new ProgramButton();
         this.closeBtn.style = {"upSkin":"UISwf_HuSongCard_CloseBtn"};
         addChild(this.closeBtn);
         this.closeBtn.x = (this.width - this.closeBtn.width) / 2;
         this.closeBtn.y = this.height - this.closeBtn.height - 20;
         this.closeBtn.addEventListener(MouseEvent.CLICK,this.onCloseHandler,false,0,true);
         this.closeBtn.visible = false;
         var _loc6_:Class = ApplicationDomain.currentDomain.getDefinition("UISwf_HuSongCard_time") as Class;
         this.passtimeBg = new _loc6_() as MovieClip;
         addChild(this.passtimeBg);
         this.passtimeBg.x = (this.width - this.passtimeBg.width) / 2 + 250;
         this.passtimeBg.y = this.height - this.passtimeBg.height - 30;
         TimerManager.getInstance().add(this.timerHandler);
      }
      
      public function destroy() : void
      {
         var _loc1_:PrizeCard = null;
         for each(_loc1_ in this.cards)
         {
            _loc1_.removeEventListener(MouseEvent.CLICK,this.onClickCardHandler);
            _loc1_.destroy();
            _loc1_ = null;
         }
         this.startBtn.removeEventListener(MouseEvent.CLICK,this.onStartHandler);
         this.closeBtn.removeEventListener(MouseEvent.CLICK,this.onCloseHandler);
         TimerManager.getInstance().remove(this.timerHandler);
         while(this.numChildren > 0)
         {
            removeChildAt(0);
         }
      }
      
      private function clickCard(param1:PrizeCard) : void
      {
         var _loc2_:PrizeCard = null;
         this.resultCell = param1;
         for each(_loc2_ in this.cards)
         {
            _loc2_.click = false;
         }
         HuSongQuestManager.getInstance().requestFanPaiResult();
      }
   }
}

