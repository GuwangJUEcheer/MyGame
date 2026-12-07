package com.mxw.uifl.controls.juedou
{
   import com.mxw.common.data.items.ItemData;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.display.UISwfMovieClipAgent;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.controls.prize.PrizeItemCell;
   import flash.display.DisplayObject;
   import flash.display.MovieClip;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.system.ApplicationDomain;
   
   public class JueDouItemCell extends Sprite
   {
      
      private var _statLabel:MGlowLabel;
      
      private var _descLabel:MGlowLabel;
      
      private var _descLabelBg:Sprite;
      
      private var _bg:Sprite;
      
      private var _info:PrizeInfo;
      
      private var _LingJiangBtn:MButton3;
      
      private var _cells:Array;
      
      private var _id:int;
      
      private var _checkedImg:MovieClip;
      
      public function JueDouItemCell(param1:int)
      {
         super();
         this._id = param1;
         this.init();
      }
      
      public function destroy() : void
      {
         var _loc1_:PrizeItemCell = null;
         for each(_loc1_ in this._cells)
         {
            _loc1_.removeData();
         }
         while(this.numChildren > 0)
         {
            removeChildAt(0);
         }
         if(this._LingJiangBtn)
         {
            this._LingJiangBtn.removeEventListener(MouseEvent.CLICK,this.lingQuHandler);
         }
      }
      
      public function updateView(param1:PrizeInfo) : void
      {
         if(!param1)
         {
            return;
         }
         this._info = param1;
         if(!this._LingJiangBtn)
         {
            return;
         }
         if(Boolean(this._checkedImg) && Boolean(this._checkedImg.parent))
         {
            this._checkedImg.parent.removeChild(this._checkedImg);
            this._checkedImg = null;
         }
         this._LingJiangBtn.enabled = false;
         this._LingJiangBtn.visible = true;
         this._descLabel.text = param1.desc;
         var _loc2_:int = param1.curStage;
         if(_loc2_ >= param1.reqStage)
         {
            this._statLabel.color = UIConfig.UI_GREEN;
            this._statLabel.text = CN.replaceString(LangUtil.get("JUEDOU_STAT_TXT_2"),_loc2_,param1.reqStage);
            if(JueDouManager.getInstance().isLingQu(this._id))
            {
               this._LingJiangBtn.visible = false;
               this._checkedImg = new UISwfMovieClipAgent("UISwf_CheckIn_CheckedImg",true).mcIgnoreLoading;
               this._checkedImg.x = this._LingJiangBtn.x;
               this._checkedImg.y = this._LingJiangBtn.y - 8;
               addChild(this._checkedImg);
            }
            else
            {
               this._LingJiangBtn.enabled = true;
            }
         }
         else
         {
            this._statLabel.color = UIConfig.UI_RED;
            this._statLabel.text = CN.replaceString(LangUtil.get("JUEDOU_STAT_TXT_1"),_loc2_,param1.reqStage);
         }
         this.showItemView(param1.prizes);
      }
      
      private function init() : void
      {
         var _loc1_:Class = null;
         var _loc2_:Sprite = null;
         var _loc3_:DisplayObject = null;
         this._bg = new MPane_background();
         this._bg.width = 480;
         this._bg.height = 55;
         addChild(this._bg);
         this._descLabelBg = new MPane_background();
         this._descLabelBg.width = 280;
         this._descLabelBg.height = 45;
         this._descLabelBg.x = UIConfig.BORDER_GAP;
         this._descLabelBg.y = UIConfig.BORDER_GAP;
         if(this._id >= 1 && this._id <= 5)
         {
            _loc1_ = ApplicationDomain.currentDomain.getDefinition("UISwf_JueDou_Bg1") as Class;
            _loc2_ = new _loc1_() as Sprite;
            _loc2_.width = 480;
            _loc2_.height = 55;
            addChild(this._descLabelBg);
            addChild(_loc2_);
         }
         else if(this._id >= 6)
         {
            _loc1_ = ApplicationDomain.currentDomain.getDefinition("UISwf_JueDou_Bg2") as Class;
            _loc2_ = new _loc1_() as Sprite;
            _loc2_.width = 480;
            _loc2_.height = 55;
            addChild(_loc2_);
            addChild(this._descLabelBg);
         }
         else
         {
            addChild(this._descLabelBg);
         }
         this._descLabel = new MGlowLabel();
         this._descLabel.adjustContent = false;
         this._descLabel.setSize(this._descLabelBg.width - 100,20);
         this._descLabel.setPosition(this._descLabelBg.x + UIConfig.BORDER_GAP,this._descLabelBg.y + (this._descLabelBg.height - 20) / 2);
         this._descLabel.color = UIConfig.UI_WHITE;
         addChild(this._descLabel);
         this._statLabel = new MGlowLabel();
         this._statLabel.adjustContent = false;
         this._statLabel.setSize(100,20);
         this._statLabel.setPosition(this._descLabel.x + this._descLabel.width,this._descLabel.y);
         addChild(this._statLabel);
         _loc3_ = new TableSeparatorLineF();
         _loc3_.height = 50;
         _loc3_.x = this._bg.x + this._bg.width - 80;
         _loc3_.y = this._bg.y + 4;
         addChild(_loc3_);
         this._LingJiangBtn = new MButtonF();
         this._LingJiangBtn.width = UIConfig.btn_width_four;
         this._LingJiangBtn.x = _loc3_.x + 10;
         this._LingJiangBtn.y = (this._bg.height - this._LingJiangBtn.height) / 2;
         this._LingJiangBtn.text = LangUtil.get("OLDPLAYER_QIANDAO_BTN");
         this._LingJiangBtn.addEventListener(MouseEvent.CLICK,this.lingQuHandler);
         addChild(this._LingJiangBtn);
         this.updateView(this._info);
      }
      
      private function showItemView(param1:Array) : void
      {
         var _loc3_:PrizeItemInfo = null;
         var _loc4_:ItemData = null;
         var _loc5_:PrizeItemCell = null;
         this._cells = [];
         var _loc2_:uint = 0;
         while(_loc2_ < param1.length)
         {
            _loc3_ = param1[_loc2_];
            _loc4_ = ItemFactory.createSingleItem(_loc3_.itemid);
            _loc4_.count = _loc3_.count;
            _loc4_.canTrade = false;
            _loc5_ = new PrizeItemCell();
            _loc5_.x = this._descLabelBg.x + this._descLabelBg.width + (_loc5_.width + 5) * _loc2_ + 10;
            _loc5_.y = 7;
            _loc5_.setCellValue(_loc4_);
            addChild(_loc5_);
            _loc5_.setPic();
            this._cells.push(_loc5_);
            _loc2_++;
         }
      }
      
      private function lingQuHandler(param1:MouseEvent) : void
      {
         JueDouManager.getInstance().requestGainPrize(this._id);
      }
   }
}

