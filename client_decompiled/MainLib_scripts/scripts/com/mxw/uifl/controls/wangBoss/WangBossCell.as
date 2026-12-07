package com.mxw.uifl.controls.wangBoss
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.managers.DatManager;
   import com.mxw.common.gameCommon.managers.DatManagerEvent;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.PicTool;
   import com.mxw.common.tools.StringTool;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.tips.MToolTipText;
   import com.mxw.uifl.base.managers.PopUpMananger;
   import com.mxw.uifl.base.utils.BaseUtil;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.text.TextField;
   import flash.text.TextFormat;
   import flash.text.TextFormatAlign;
   
   public class WangBossCell extends Sprite
   {
      
      private var serialText:TextField;
      
      private var instructionLabel:MLabel;
      
      private var typeText:MLabel;
      
      private var _data:Object;
      
      private var levelLabel:MLabel;
      
      private var levelText:MLabel;
      
      private var potraitBg:Sprite;
      
      private var nameText:MLabel;
      
      private var timeText:MLabel;
      
      private var killBtn:MButton3;
      
      private var toolTip:MToolTipText;
      
      private var killToolTip:MToolTipText;
      
      private var timeLabel:MLabel;
      
      private var mapText:MLabel;
      
      private var killToolTip1:MToolTipText;
      
      private var background:Sprite;
      
      private var mapLabel:MLabel;
      
      private var _datValue:Object;
      
      private var mobPotraitBg:Sprite;
      
      private var starSprite:Sprite;
      
      public function WangBossCell()
      {
         super();
         this.createUI();
      }
      
      private function __skill(param1:MouseEvent) : void
      {
         API.characterHandler.MovePlayerToMap(this._data.mapid);
         API.guajiHandler.isStart = false;
      }
      
      public function setData(param1:Object) : void
      {
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         var _loc7_:String = null;
         var _loc8_:String = null;
         this._datValue = param1;
         var _loc2_:Object = PicTool.getMonsterObject(param1.mobid);
         if(_loc2_ == null)
         {
            DatManager.getInstance().addEventListener(DatManagerEvent.DATCOMPLETE,this.oncompleteMobDat);
            return;
         }
         this.setLabelText();
         this.killBtn.visible = true;
         this._data = param1;
         this.mobPotraitBg = PicTool.getWangBossPic(param1.index);
         this.potraitBg.addChild(this.mobPotraitBg);
         var _loc3_:int = int(int(ObjectAccessor.getFromObject(_loc2_,["info","level"])) || 0);
         this.serialText.text = "";
         this.nameText.text = StringTool.getMobString(param1.mobid) ? StringTool.getMobString(param1.mobid) : "";
         this.typeText.text = param1.levelDesc;
         this.levelText.text = CN.replaceString(LangUtil.get("WANG_BOSS_CELL_JI"),_loc3_ ? _loc3_ : "");
         this.mapText.text = StringTool.getMapString(param1.mapid);
         if(param1.alive)
         {
            this.timeText.text = CN.WANG_BOSS_NOT_DIED;
            if(!this.killToolTip)
            {
               this.killToolTip = MToolTipText.createToolTip(PopUpMananger.stage,this.mapText,CN.WANG_BOSS_KILL);
            }
            if(!this.killToolTip1)
            {
               this.killToolTip1 = MToolTipText.createToolTip(PopUpMananger.stage,this.killBtn,CN.WANG_BOSS_KILL);
            }
         }
         else
         {
            _loc5_ = Math.floor(param1.nextTime / 3600);
            _loc6_ = param1.nextTime % 3600 / 60;
            _loc7_ = _loc5_ < 10 ? "0" + _loc5_ : _loc5_ + "";
            _loc8_ = _loc6_ < 10 ? "0" + _loc6_ : _loc6_ + "";
            this.timeText.text = _loc7_ + ":" + _loc8_;
            if(this.killToolTip)
            {
               this.killToolTip.removeTip();
               this.killToolTip = null;
            }
            if(this.killToolTip1)
            {
               this.killToolTip1.removeTip();
               this.killToolTip1 = null;
            }
         }
         var _loc4_:String = CN.replaceString(CN.WANG_BOSS_TIP,param1.mobDesc,param1.dropDesc);
         this.toolTip = MToolTipText.createToolTip(stage,this.potraitBg,_loc4_);
         this.createStarContainer(param1.dropStars);
      }
      
      private function createUI() : void
      {
         var _loc2_:Sprite = null;
         this.background = new MPane_background();
         this.background.width = 183;
         this.background.height = 250;
         addChild(this.background);
         this.potraitBg = new PetPic_background();
         this.potraitBg.width = 183 - 4 * 2;
         this.potraitBg.height = 118;
         this.potraitBg.x = this.potraitBg.y = 4;
         addChild(this.potraitBg);
         var _loc1_:TextFormat = new TextFormat();
         _loc1_.align = TextFormatAlign.RIGHT;
         this.serialText = new TextField();
         this.serialText.width = this.potraitBg.width - 10;
         this.serialText.height = 18;
         this.serialText.setTextFormat(_loc1_);
         this.serialText.defaultTextFormat = _loc1_;
         this.serialText.selectable = false;
         this.serialText.textColor = UIConfig.UI_WHITE;
         this.serialText.filters = BaseUtil.getGlowFilter();
         this.serialText.multiline = false;
         this.serialText.x = this.potraitBg.x + 5;
         this.serialText.y = this.potraitBg.y + 5;
         addChild(this.serialText);
         this.nameText = BaseUtil.getLabel("",UIConfig.UI_ORANGE);
         this.nameText.width = this.serialText.width;
         this.nameText.height = 18;
         this.nameText.adjustContent = false;
         this.nameText.x = this.potraitBg.x + 5;
         this.nameText.y = this.potraitBg.y + this.potraitBg.height + 3;
         addChild(this.nameText);
         this.typeText = BaseUtil.getLabel("",UIConfig.UI_ORANGE);
         this.typeText.width = 30;
         this.typeText.height = 18;
         this.typeText.adjustContent = false;
         this.typeText.x = this.potraitBg.x + this.potraitBg.width - this.typeText.width;
         this.typeText.y = this.potraitBg.y + this.potraitBg.height + 3;
         addChild(this.typeText);
         _loc2_ = new MPane_background();
         _loc2_.width = this.potraitBg.width;
         _loc2_.height = 99;
         _loc2_.x = this.potraitBg.x;
         _loc2_.y = this.typeText.y + this.typeText.height + 3;
         addChild(_loc2_);
         this.levelLabel = BaseUtil.getLabel("",16565145);
         this.levelLabel.height = 18;
         this.levelLabel.width = 60;
         this.levelLabel.adjustContent = false;
         this.levelLabel.x = _loc2_.x + 10;
         this.levelLabel.y = _loc2_.y + 5;
         this.levelLabel.text = CN.WANG_BOSS_CELL_LEVEL;
         addChild(this.levelLabel);
         this.levelText = BaseUtil.getLabel("",UIConfig.UI_WHITE);
         this.levelText.height = 18;
         this.levelText.width = 70;
         this.levelText.adjustContent = false;
         this.levelText.x = this.levelLabel.x + this.levelLabel.width - 2;
         this.levelText.y = this.levelLabel.y;
         addChild(this.levelText);
         this.mapLabel = BaseUtil.getLabel("",16565145);
         this.mapLabel.height = 18;
         this.mapLabel.width = 60;
         this.mapLabel.adjustContent = false;
         this.mapLabel.x = this.levelLabel.x;
         this.mapLabel.y = this.levelLabel.y + this.levelLabel.height + 3;
         this.mapLabel.text = CN.WANG_BOSS_REFURBISH_MAP;
         addChild(this.mapLabel);
         var _loc3_:TextFormat = new TextFormat();
         _loc3_.underline = true;
         this.mapText = BaseUtil.getLabel("",UIConfig.UI_GREEN);
         this.mapText.height = 18;
         this.mapText.width = 70;
         this.mapText.adjustContent = false;
         this.mapText.x = this.levelText.x;
         this.mapText.y = this.mapLabel.y;
         this.mapText.addEventListener(MouseEvent.CLICK,this.__gotoMap,false,0,true);
         addChild(this.mapText);
         this.timeLabel = BaseUtil.getLabel("",16565145);
         this.timeLabel.height = 18;
         this.timeLabel.adjustContent = false;
         this.timeLabel.width = 60;
         this.timeLabel.x = this.mapLabel.x;
         this.timeLabel.y = this.mapLabel.y + this.mapLabel.height + 3;
         this.timeLabel.text = CN.WANG_BOSS_REFURBISH_TIMER;
         addChild(this.timeLabel);
         this.timeText = BaseUtil.getLabel("",UIConfig.UI_WHITE);
         this.timeText.height = 18;
         this.timeText.adjustContent = false;
         this.timeText.width = 70;
         this.timeText.x = this.levelText.x;
         this.timeText.y = this.timeLabel.y;
         addChild(this.timeText);
         this.instructionLabel = BaseUtil.getLabel("",16565145);
         this.instructionLabel.height = 18;
         this.instructionLabel.adjustContent = false;
         this.instructionLabel.width = 60;
         this.instructionLabel.x = this.timeLabel.x;
         this.instructionLabel.y = this.timeLabel.y + this.timeLabel.height + 3;
         this.instructionLabel.text = CN.WANG_BOSS_INSTRUCTION;
         addChild(this.instructionLabel);
         this.killBtn = new MWangBossKillBtnF();
         this.killBtn.x = this.mapLabel.x + 135;
         this.killBtn.y = this.mapLabel.y - 2;
         this.killBtn.addEventListener(MouseEvent.CLICK,this.__skill,false,0,true);
         addChild(this.killBtn);
      }
      
      public function removeData() : void
      {
         this.serialText.text = "";
         this.nameText.text = "";
         this.typeText.text = "";
         this.levelText.text = "";
         this.mapText.text = "";
         this.timeText.text = "";
         this.levelLabel.text = "";
         this.mapLabel.text = "";
         this.timeLabel.text = "";
         this.instructionLabel.text = "";
         this.killBtn.visible = false;
         BaseUtil.removeAllChild(this.starSprite);
         if(this.mobPotraitBg != null && Boolean(this.mobPotraitBg.parent))
         {
            this.mobPotraitBg.parent.removeChild(this.mobPotraitBg);
         }
         BaseUtil.removeAllChild(this.mobPotraitBg);
         if(this.toolTip)
         {
            this.toolTip.removeTip();
            this.toolTip = null;
         }
      }
      
      private function __gotoMap(param1:MouseEvent) : void
      {
         API.characterHandler.MovePlayerToMap(this._data.mapid);
         API.guajiHandler.isStart = false;
      }
      
      private function oncompleteMobDat(param1:DatManagerEvent) : void
      {
         var _loc2_:Object = null;
         if(param1.datType == ImgType.Mob)
         {
            _loc2_ = PicTool.getMonsterObject(this._datValue.mobid);
            if(_loc2_)
            {
               DatManager.getInstance().removeEventListener(DatManagerEvent.DATCOMPLETE,this.oncompleteMobDat);
               this.setData(this._datValue);
            }
         }
      }
      
      private function createStarContainer(param1:String) : void
      {
         var _loc3_:int = 0;
         var _loc4_:Sprite = null;
         var _loc5_:int = 0;
         this.starSprite = new Sprite();
         var _loc2_:Array = param1.split(".");
         var _loc6_:int = 0;
         while(_loc6_ < _loc2_[0])
         {
            _loc4_ = new StarLevelIconF();
            _loc4_.x = _loc5_;
            _loc5_ += _loc4_.width;
            _loc3_ += _loc4_.width;
            this.starSprite.addChild(_loc4_);
            _loc6_++;
         }
         if(_loc2_.length > 1)
         {
            _loc4_ = new StarHollowF();
            _loc4_.x = _loc5_;
            _loc3_ += _loc4_.width;
            this.starSprite.addChild(_loc4_);
         }
         this.starSprite.graphics.beginFill(0,0);
         this.starSprite.graphics.drawRect(0,0,_loc3_,13);
         this.starSprite.graphics.endFill();
         this.starSprite.x = this.levelText.x;
         this.starSprite.y = this.instructionLabel.y + 4;
         addChild(this.starSprite);
      }
      
      private function setLabelText() : void
      {
         this.levelLabel.text = CN.WANG_BOSS_CELL_LEVEL;
         this.mapLabel.text = CN.WANG_BOSS_REFURBISH_MAP;
         this.timeLabel.text = CN.WANG_BOSS_REFURBISH_TIMER;
         this.instructionLabel.text = CN.WANG_BOSS_INSTRUCTION;
      }
   }
}

