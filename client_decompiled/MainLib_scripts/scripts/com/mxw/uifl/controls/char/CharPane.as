package com.mxw.uifl.controls.char
{
   import com.mxw.common.API;
   import com.mxw.common.data.items.ItemFactory;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.gameCommon.utils.MathAD;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.enums.EquipmentPosition;
   import com.mxw.data.item.CocoEquip;
   import com.mxw.uifl.base.controls.MBar;
   import com.mxw.uifl.base.controls.tips.MToolTipText;
   import com.mxw.uifl.controls.spousal.WeddingWindowController;
   import com.mxw.uifl.events.ItemEvent;
   import com.mxw.uifl.events.TradeWindowEvent;
   import com.mxw.uifl.events.TroopWindowEvent;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   import flash.geom.Rectangle;
   import flash.text.TextFormat;
   
   public class CharPane extends Sprite
   {
      
      public var levelCell:CharInfoCell;
      
      public var nameCell:CharInfoCell;
      
      public var secondAttributePane:CharSecondAttributePane;
      
      public var breathBar:MBar;
      
      public var fameCell:CharInfoCell;
      
      public var spouseCell:CharInfoCell;
      
      private var combatExtraAttrBg:Sprite;
      
      private var _isMyself:Boolean;
      
      private var _yiZhiTip:MToolTipText;
      
      public var expBar:MBar;
      
      public var equipPane:EquipPane;
      
      public var jobCell:CharInfoCell;
      
      private var expBarToolTip:MToolTipText;
      
      private var breathBarToolTip:MToolTipText;
      
      public var pointInfoPane:CharPointInfoPane;
      
      public var hpBar:MBar;
      
      public var familyCell:CharInfoCell;
      
      public var mpBar:MBar;
      
      public var yizhiCell:CharInfoCell;
      
      public var addPointPane:CharAddPointPane;
      
      public var combatExtraAttrPane:CharSecondAttributePane;
      
      private var combatExtraAttrExtendPane:CharSecondAttributePane;
      
      private var combatExtraAttrBaseHeight:Number;
      
      private var _renameBtn:MButtonF;
      
      public function CharPane()
      {
         super();
         this.init();
      }
      
      private function updateExpBarToolTip(param1:MouseEvent = null) : void
      {
         var _loc2_:String = CN.replaceString(CN.CHARACTOR_EXP_TIP2,this.expBar.current,this.expBar.total);
         if(!this.expBarToolTip)
         {
            this.expBarToolTip = MToolTipText.createToolTip(stage,this.expBar.tf,_loc2_);
         }
         else
         {
            this.expBarToolTip.text = _loc2_;
         }
      }
      
      public function setAbilityPoint(param1:int) : void
      {
         if(this._isMyself)
         {
            this.addPointPane.setAbilityPoint(param1);
         }
      }
      
      private function __trade(param1:TradeWindowEvent) : void
      {
         var _loc2_:TradeWindowEvent = new TradeWindowEvent(TradeWindowEvent.TRADE_INVITE);
         _loc2_.charId = param1.charId;
         dispatchEvent(_loc2_);
      }
      
      public function setFamilyName(param1:String) : void
      {
         this.familyCell.text = param1 ? param1 : "-";
      }
      
      private function __troopInvite(param1:TroopWindowEvent) : void
      {
         var _loc2_:TroopWindowEvent = new TroopWindowEvent(TroopWindowEvent.INVITE);
         _loc2_.charName = param1.charName;
         dispatchEvent(_loc2_);
      }
      
      public function setFame(param1:String) : void
      {
         this.fameCell.text = param1 ? param1 : "-";
      }
      
      private function init() : void
      {
         this.yizhiCell = new CharInfoCellF();
         this.yizhiCell.x = this.spouseCell.x;
         this.yizhiCell.y = this.expBar.y - 2;
         addChild(this.yizhiCell);
         this.addPointPane.visible = this.pointInfoPane.visible = false;
         this.nameCell.init(CN.CHARACTOR_NAME + "：",140,40,16565145,UIConfig.UI_GREEN);
         this._renameBtn = new MButtonF();
         this._renameBtn.isScale9Grid = true;
         this._renameBtn.text = "改";
         this._renameBtn.width = 20;
         this._renameBtn.height = 20;
         this._renameBtn.x = this.nameCell.x + 138;
         this._renameBtn.y = this.nameCell.y;
         this._renameBtn.addEventListener(MouseEvent.CLICK,this.onRenameClick,false,0,true);
         addChild(this._renameBtn);
         this.levelCell.init(CN.CHARACTOR_LEVEL + "：",91,40);
         this.jobCell.init(CN.CHARACTOR_JOB + "：",140,40);
         this.familyCell.init(CN.CHARACTOR_FAMILY + "：",140,40);
         this.fameCell.init(CN.CHARACTOR_POPULAR + "：",91,40);
         this.spouseCell.init(CN.CHARACTOR_SPOUSE + "：",140,40);
         this.yizhiCell.init(LangUtil.get("YIZHI_NAME") + "：",140,40);
         this.equipPane.addEventListener(ItemEvent.USE,this._useItem,false,0,true);
         this.pointInfoPane.addEventListener(TradeWindowEvent.TRADE_INVITE,this.__trade,false,0,true);
         this.pointInfoPane.addEventListener(TroopWindowEvent.INVITE,this.__troopInvite,false,0,true);
         this.hpBar.mLabel.text = CN.CHARACTOR_HP;
         this.mpBar.mLabel.text = CN.CHARACTOR_MP;
         this.hpBar.setLabelWidth(44);
         this.mpBar.setLabelWidth(44);
         this.expBar.width = 75;
         this.expBar.labelText = CN.CHARACTOR_EXP;
         this.expBar.setLabelWidth(38);
         this.breathBar.labelText = CN.CHARACTOR_BREATH;
         this.breathBar.width = 75;
         this.breathBar.x = this.levelCell.x;
         this.breathBar.setLabelWidth(26);
         this.expBar.x = this.familyCell.x;
         this.setBarStyle(this.hpBar);
         this.setBarStyle(this.mpBar);
         this.setBarStyle(this.expBar);
         this.setBarStyle(this.breathBar);
         this.expBar.showPercent = this.breathBar.showPercent = true;
         this.combatExtraAttrBg = new MYellow_background();
         this.combatExtraAttrBg.x = this.secondAttributePane.x + this.secondAttributePane.width + 8;
         this.combatExtraAttrBg.y = this.secondAttributePane.y;
         this.combatExtraAttrBg.width = this.secondAttributePane.width;
         this.combatExtraAttrBg.height = this.secondAttributePane.height;
         this.combatExtraAttrBg.visible = false;
         this.combatExtraAttrBg.mouseEnabled = false;
         this.combatExtraAttrBg.mouseChildren = false;
         addChild(this.combatExtraAttrBg);
         this.combatExtraAttrPane = new CharSecondAttributePaneF();
         this.combatExtraAttrPane.x = this.combatExtraAttrBg.x;
         this.combatExtraAttrPane.y = this.combatExtraAttrBg.y;
         this.combatExtraAttrPane.setTitleText("其他属性");
         this.combatExtraAttrPane.visible = false;
         this.combatExtraAttrPane.extraAttrBtn.visible = false;
         this.combatExtraAttrPane.extraAttrBtn.mouseEnabled = false;
         addChild(this.combatExtraAttrPane);
         this.combatExtraAttrExtendPane = new CharSecondAttributePaneF();
         this.combatExtraAttrExtendPane.x = this.combatExtraAttrPane.x;
         this.combatExtraAttrExtendPane.y = this.combatExtraAttrPane.y;
         this.combatExtraAttrExtendPane.setTitleText("");
         this.combatExtraAttrExtendPane.visible = false;
         this.combatExtraAttrExtendPane.extraAttrBtn.visible = false;
         this.combatExtraAttrExtendPane.extraAttrBtn.mouseEnabled = false;
         addChild(this.combatExtraAttrExtendPane);
         this.combatExtraAttrBaseHeight = this.secondAttributePane.height;
         this.secondAttributePane.extraAttrBtn.addEventListener(MouseEvent.CLICK,this.onToggleCombatExtraAttr,false,0,true);
         this.setToolTip();
      }
      
      private function setToolTip() : void
      {
         this.expBar.mLabel.mouseEnabled = true;
         this.breathBar.mLabel.mouseEnabled = true;
         this.hpBar.mLabel.mouseEnabled = true;
         this.mpBar.mLabel.mouseEnabled = true;
         this.expBar.tf.mouseEnabled = true;
         this.breathBar.tf.mouseEnabled = true;
         MToolTipText.createToolTip(stage,this.fameCell.mInfoLabel,CN.CHARACTOR_POPULAR_TIP);
         MToolTipText.createToolTip(stage,this.familyCell.mInfoLabel,CN.CHARACTOR_FAMILY_TIP);
         MToolTipText.createToolTip(stage,this.spouseCell.mInfoLabel,CN.CHARACTOR_SPOUSE_TIP);
         MToolTipText.createToolTip(stage,this.expBar.mLabel,CN.CHARACTOR_EXP_TIP);
         MToolTipText.createToolTip(stage,this.breathBar.mLabel,CN.CHARACTOR_BREATH_TIP);
         MToolTipText.createToolTip(stage,this.hpBar.mLabel,CN.CHARACTOR_HP_TIP);
         MToolTipText.createToolTip(stage,this.mpBar.mLabel,CN.CHARACTOR_MP_TIP);
         this.updateExpBarToolTip();
         this.updateBreathBarToolTip();
         this.expBar.addEventListener(MouseEvent.MOUSE_OVER,this.updateExpBarToolTip,false,0,true);
         this.breathBar.addEventListener(MouseEvent.MOUSE_OVER,this.updateBreathBarToolTip,false,0,true);
      }
      
      public function setMyImgChar(param1:int) : void
      {
         this.equipPane.setMyImgChar(API.dataCenter.playerId);
      }
      
      public function setData(param1:Object) : void
      {
         this.nameCell.text = param1.name ? param1.name : "-";
         this.levelCell.text = param1.level;
         this.jobCell.text = param1.job;
         this.familyCell.text = param1.family ? param1.family : "-";
         this.fameCell.text = param1.fame;
         if(this._isMyself)
         {
            this.spouseCell.text = WeddingWindowController.getInstance().isWedding == true ? WeddingWindowController.getInstance().Data.name : "-";
         }
         else
         {
            this.spouseCell.text = Boolean(param1.spouse) && param1.spouse != "" ? param1.spouse : "-";
         }
         this.hpBar.setData(param1.hp,param1.maxHp);
         this.mpBar.setData(param1.mp,param1.maxMp);
         this.expBar.setData(param1.experience,param1.maxExp);
         this.breathBar.setData(param1.breath,UIConfig.ZQ_MAX);
         this.secondAttributePane.setData(param1);
         this.updateCombatExtraAttrPane(param1);
         if(this._isMyself)
         {
            this.addPointPane.setData(param1);
         }
         else
         {
            this.pointInfoPane.setData(param1);
            this.equipPane.setOtherImgChar(param1.face);
         }
      }
      
      public function set isMyself(param1:Boolean) : void
      {
         this._isMyself = param1;
         this.equipPane.isMyself = param1;
         this.addPointPane.visible = param1;
         this.pointInfoPane.visible = !param1;
         if(!param1)
         {
            this.equipPane.removeMouseEvents();
            this.equipPane.removeLingQiMouseEvt();
            this.equipPane.removeRenJuMouseEvt();
         }
         this.combatExtraAttrBg.visible = false;
         this.combatExtraAttrPane.visible = false;
         this.combatExtraAttrExtendPane.visible = false;
      }
      
      private function updateBreathBarToolTip(param1:MouseEvent = null) : void
      {
         var _loc2_:String = CN.replaceString(CN.CHARACTOR_BREATH_TIP2,this.breathBar.current,this.breathBar.total);
         if(!this.breathBarToolTip)
         {
            this.breathBarToolTip = MToolTipText.createToolTip(stage,this.breathBar.tf,_loc2_);
         }
         else
         {
            this.breathBarToolTip.text = _loc2_;
         }
      }
      
      override public function get width() : Number
      {
         return 422;
      }
      
      public function setYiZhiData(param1:int, param2:String) : void
      {
         this.yizhiCell.text = param1 + "";
         if(this._yiZhiTip)
         {
            this._yiZhiTip.removeTip();
            this._yiZhiTip = null;
         }
         this._yiZhiTip = MToolTipText.createToolTip(API.stage,this.yizhiCell,param2);
      }
      
      private function setBarStyle(param1:MBar) : void
      {
         var _loc2_:TextFormat = new TextFormat();
         _loc2_.bold = false;
         _loc2_.color = 16565145;
         param1.mLabel.textFormat = _loc2_;
      }
      
      public function setSpouseCellText() : void
      {
         this.spouseCell.text = API.dataCenter.stats.name;
      }
      
      private function _useItem(param1:ItemEvent) : void
      {
         var _loc2_:ItemEvent = new ItemEvent(ItemEvent.USE);
         _loc2_.data = param1.data;
         dispatchEvent(_loc2_);
      }
      
      private function onRenameClick(param1:MouseEvent) : void
      {
         if(this._isMyself)
         {
            ChangeNameWindow.show();
         }
         else if(UIConfig.otherCharData && UIConfig.otherCharData.name)
         {
            API.client.requestOtherHistoryNamesByName(UIConfig.otherCharData.name);
         }
      }
      
      private function onToggleCombatExtraAttr(param1:MouseEvent) : void
      {
         var _loc2_:Boolean = !this.combatExtraAttrPane.visible;
         this.combatExtraAttrBg.visible = _loc2_;
         this.combatExtraAttrPane.visible = _loc2_;
         this.combatExtraAttrExtendPane.visible = _loc2_ && this.hasCombatExtraExtendRows();
      }
      
      private function updateCombatExtraAttrPane(param1:Object) : void
      {
         var _loc2_:Array = this.collectCombatExtraAttrRows(param1);
         this.setupCombatExtraAttrCell(this.combatExtraAttrPane.attackCell,"伤 害 减 免",Boolean(param1) ? param1.damageReduce : 0);
         this.setupCombatExtraAttrCell(this.combatExtraAttrPane.defenceCell,"伤 害 反 弹",Boolean(param1) ? param1.damageReflect : 0);
         this.setupCombatExtraAttrCell(this.combatExtraAttrPane.strongCell,"无 视 防 御",Boolean(param1) ? param1.ignoreDef : 0);
         this.combatExtraAttrPane.avoidRatioCell.visible = false;
         this.combatExtraAttrPane.attackSpeedCell.visible = false;
         this.combatExtraAttrPane.moveSpeedCell.visible = false;
         this.updateCombatExtraExtendPane(_loc2_);
         this.resizeCombatExtraAttrBg(_loc2_.length);
      }
      
      private function collectCombatExtraAttrRows(param1:Object) : Array
      {
         var _loc2_:Object = null;
         var _loc3_:Object = null;
         var _loc4_:Object = null;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         var _loc7_:Array = [];
         var _loc8_:Array = [];
         var _loc9_:Object = {
            "4":0,
            "5":0,
            "1":0,
            "2":0,
            "6":0,
            "7":0
         };
         _loc7_ = this.getCombatExtraEquipList(param1);
         for each(_loc2_ in _loc7_)
         {
            if(!(!_loc2_ || !_loc2_.specialAttrList || !this.isCombatExtraRoleEquip(_loc2_)))
            {
               _loc5_ = this.isCombatExtraTransformCard(_loc2_) ? 4 : 3;
               _loc6_ = 0;
               while(_loc6_ < _loc2_.specialAttrList.length && _loc6_ < _loc5_)
               {
                  _loc3_ = _loc2_.specialAttrList[_loc6_];
                  if(_loc3_ && _loc9_.hasOwnProperty(_loc3_.subAttrType) && Number(_loc3_.subArrtValue) > 0)
                  {
                     _loc9_[_loc3_.subAttrType] += int(_loc3_.subArrtValue);
                  }
                  _loc6_++;
               }
            }
         }
         for each(_loc4_ in [{
            "type":4,
            "label":"攻 击 加 成"
         },{
            "type":5,
            "label":"防 御 加 成"
         },{
            "type":1,
            "label":"生 命 加 成"
         },{
            "type":2,
            "label":"查克拉加成"
         },{
            "type":6,
            "label":"暴 击 加 成"
         },{
            "type":7,
            "label":"闪 避 加 成"
         }])
         {
            if(int(_loc9_[_loc4_.type]) > 0)
            {
               _loc8_.push({
                  "label":_loc4_.label,
                  "value":int(_loc9_[_loc4_.type])
               });
            }
         }
         return _loc8_;
      }
      
      private function getCombatExtraEquipList(param1:Object) : Array
      {
         var _loc2_:Array = [];
         var _loc3_:Object = null;
         var _loc4_:Object = null;
         var _loc5_:Array = null;
         var _loc6_:Boolean = false;
         var _loc7_:Object = null;
         if(Boolean(param1) && Boolean(param1.equippedItems))
         {
            _loc2_ = (param1.equippedItems as Array).concat();
         }
         if(!_loc2_)
         {
            _loc2_ = [];
         }
         if(!(param1 && param1.petList))
         {
            return _loc2_;
         }
         _loc5_ = param1.petList as Array;
         if(!_loc5_)
         {
            return _loc2_;
         }
         for each(_loc3_ in _loc5_)
         {
            if(_loc3_ && (_loc3_.status == 1 || _loc3_.position == 0) && _loc3_.equips)
            {
               for each(_loc4_ in _loc3_.equips)
               {
                  if(_loc4_)
                  {
                     _loc6_ = false;
                     for each(_loc7_ in _loc2_)
                     {
                        if(_loc7_ && _loc7_.position == _loc4_.position && _loc7_.id == _loc4_.itemId)
                        {
                           _loc6_ = true;
                           break;
                        }
                     }
                     if(!_loc6_)
                     {
                        _loc2_.push(ItemFactory.getEqpItemData(_loc4_ as CocoEquip));
                     }
                  }
               }
               break;
            }
         }
         return _loc2_;
      }
      
      private function updateCombatExtraExtendPane(param1:Array) : void
      {
         var _loc2_:int = 0;
         var _loc3_:Array = [this.combatExtraAttrExtendPane.attackCell,this.combatExtraAttrExtendPane.defenceCell,this.combatExtraAttrExtendPane.strongCell,this.combatExtraAttrExtendPane.avoidRatioCell,this.combatExtraAttrExtendPane.attackSpeedCell,this.combatExtraAttrExtendPane.moveSpeedCell];
         var _loc4_:CharInfoCell = null;
         var _loc5_:Number = this.combatExtraAttrPane.defenceCell.y - this.combatExtraAttrPane.attackCell.y;
         var _loc6_:Number = this.combatExtraAttrPane.strongCell.y + _loc5_ - this.combatExtraAttrExtendPane.attackCell.y;
         var _loc8_:Number = this.combatExtraAttrPane.strongCell.y + _loc5_;
         this.combatExtraAttrExtendPane.y = this.combatExtraAttrPane.y + _loc8_;
         while(_loc2_ < _loc3_.length)
         {
            _loc4_ = _loc3_[_loc2_];
            if(_loc2_ < param1.length)
            {
               this.setupCombatExtraAttrCell(_loc4_,param1[_loc2_].label,param1[_loc2_].value);
               _loc4_.visible = true;
            }
            else
            {
               _loc4_.visible = false;
            }
            _loc2_++;
         }
         if(param1.length > 0)
         {
            this.combatExtraAttrExtendPane.scrollRect = new Rectangle(0,this.combatExtraAttrExtendPane.attackCell.y - 2,this.combatExtraAttrBg.width,_loc5_ * param1.length + this.combatExtraAttrExtendPane.attackCell.height + 4);
         }
         else
         {
            this.combatExtraAttrExtendPane.scrollRect = null;
         }
         this.combatExtraAttrExtendPane.visible = this.combatExtraAttrPane.visible && param1.length > 0;
      }
      
      private function resizeCombatExtraAttrBg(param1:int) : void
      {
         var _loc3_:Number = this.combatExtraAttrBaseHeight;
         if(param1 > 0)
         {
            _loc3_ = this.combatExtraAttrExtendPane.y - this.combatExtraAttrPane.y + this.combatExtraAttrExtendPane.scrollRect.height + 12;
         }
         this.combatExtraAttrBg.height = _loc3_;
      }
      
      private function hasCombatExtraExtendRows() : Boolean
      {
         return this.combatExtraAttrExtendPane.attackCell.visible || this.combatExtraAttrExtendPane.defenceCell.visible || this.combatExtraAttrExtendPane.strongCell.visible || this.combatExtraAttrExtendPane.avoidRatioCell.visible || this.combatExtraAttrExtendPane.attackSpeedCell.visible || this.combatExtraAttrExtendPane.moveSpeedCell.visible;
      }
      
      private function setupCombatExtraAttrCell(param1:CharInfoCell, param2:String, param3:*) : void
      {
         param1.init(param2,134,60,UIConfig.UI_ORANGE,UIConfig.UI_GREEN);
         param1.mInfoLabel.width = 78;
         param1.mInfoText.x = 78;
         param1.mInfoText.width = 56;
         param1.mInfoLabel.color = UIConfig.UI_ORANGE;
         param1.mInfoText.color = UIConfig.UI_GREEN;
         param1.text = "+ " + this.formatCombatExtraRate(param3) + " %";
      }
      
      private function isCombatExtraTransformCard(param1:Object) : Boolean
      {
         var _loc2_:int = int(param1.id / 10000);
         return _loc2_ == 121 || _loc2_ == 205;
      }
      
      private function isCombatExtraRoleEquip(param1:Object) : Boolean
      {
         var _loc2_:int = int(param1.position);
         return MathAD.isInRange(_loc2_,EquipmentPosition.HuiZhang,EquipmentPosition.EquipA) || MathAD.isInRange(_loc2_,EquipmentPosition.PetA,EquipmentPosition.PetE) || _loc2_ == EquipmentPosition.HunJie;
      }
      
      private function formatCombatExtraRate(param1:*) : String
      {
         var _loc2_:Number = Number(param1);
         if(isNaN(_loc2_))
         {
            _loc2_ = 0;
         }
         return int(_loc2_) + "";
      }
   }
}

